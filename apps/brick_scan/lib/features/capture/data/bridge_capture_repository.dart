import 'dart:typed_data';
import 'dart:ui';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/capture_repository.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/picture_converter.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

class BridgeCaptureRepository implements CaptureRepository {
  const new(this._engine, {this._pictures = const KeepPictures()});

  final Future<rust.ScanEngine> Function() _engine;
  final PictureConverter _pictures;

  @override
  Future<Result<CapturedPage, CaptureFailure>> store(
    String imagePath, {
    required String? folderId,
    String? replacing,
  }) {
    return _guard(() async {
      final picture = await _pictures.readable(imagePath);
      try {
        return _page(
          await (await _engine()).addCapture(
            path: picture.path,
            folderId: folderId,
            replacing: replacing,
          ),
        );
      } finally {
        await _pictures.release(picture);
      }
    });
  }

  @override
  Future<Result<List<CapturedPage>, CaptureFailure>> pending() {
    return _guard(
      () async => [
        for (final capture in await (await _engine()).pendingCaptures())
          _page(capture),
      ],
    );
  }

  CapturedPage _page(rust.ScanPendingCapture capture) => CapturedPage(
    fileId: capture.fileId,
    folderId: capture.folderId,
    width: capture.width,
    height: capture.height,
    capturedAt: DateTime.fromMillisecondsSinceEpoch(
      capture.capturedAt * Duration.millisecondsPerSecond,
    ),
    detected: _found(capture.detected),
  );

  static PageCorners? _found(rust.ScanCorners? corners) => switch (corners) {
    final c? => PageCorners(
      topLeft: Offset(c.topLeftX, c.topLeftY),
      topRight: Offset(c.topRightX, c.topRightY),
      bottomRight: Offset(c.bottomRightX, c.bottomRightY),
      bottomLeft: Offset(c.bottomLeftX, c.bottomLeftY),
    ),
    null => null,
  };

  @override
  Future<Result<CapturedPage, CaptureFailure>> setCorners(
    String fileId,
    PageCorners? corners,
  ) {
    return _guard(
      () async => _page(
        await (await _engine()).setCaptureCorners(
          fileId: fileId,
          corners: _corners(corners),
        ),
      ),
    );
  }

  @override
  Future<Result<PageCorners?, CaptureFailure>> detectEdges(String fileId) {
    return _guard(
      () async =>
          _found(await (await _engine()).detectCaptureEdges(fileId: fileId)),
    );
  }

  @override
  Future<Result<Uint8List, CaptureFailure>> preview(
    String fileId,
    int maxSide,
  ) {
    return _guard(
      () async => await (await _engine()).previewCapture(
        fileId: fileId,
        maxSide: maxSide,
      ),
    );
  }

  @override
  Future<Result<void, CaptureFailure>> discard(List<String> fileIds) {
    return _guard(
      () async => await (await _engine()).discardCaptures(fileIds: fileIds),
    );
  }

  @override
  Future<Result<void, CaptureFailure>> remove(String fileId) {
    return _guard(
      () async => await (await _engine()).removeCapture(fileId: fileId),
    );
  }

  @override
  Future<Result<void, CaptureFailure>> restore(String fileId) {
    return _guard(
      () async => await (await _engine()).restoreCapture(fileId: fileId),
    );
  }

  @override
  Future<Result<void, CaptureFailure>> finaliseRemoved() {
    return _guard(
      () async => await (await _engine()).finaliseRemovedCaptures(),
    );
  }

  @override
  Future<Result<List<PageCode>, CaptureFailure>> readCodes(String fileId) {
    return _guard(() async {
      final codes = await (await _engine()).readCaptureCodes(fileId: fileId);
      return [
        for (final code in codes)
          switch (code.text) {
            final text? => ReadableCode(
              text: text,
              webAddress: code.webAddress,
            ),
            null => const UnreadableCode(),
          },
      ];
    });
  }

  @override
  Future<Result<Uint8List, CaptureFailure>> previewDocument(
    String documentId,
    int maxSide,
  ) async {
    final document = await _guard(
      () async => await (await _engine()).getDocument(id: documentId),
    );
    return switch (document) {
      Ok(value: rust.ScanDocumentDetail(pages: [final page, ...])) =>
        await _guard(
          () async => await (await _engine()).renderPage(
            pageId: page.id,
            maxSide: maxSide,
          ),
        ),
      Ok() => const Err(CaptureNotFound()),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<void, CaptureFailure>> moveToRecentlyDeleted(
    String documentId,
  ) {
    return _guard(
      () async => await (await _engine()).deleteDocument(id: documentId),
    );
  }

  @override
  Future<Result<List<CapturedPage>, CaptureFailure>> reorder(
    List<String> fileIds,
  ) {
    return _guard(
      () async => [
        for (final capture in await (await _engine()).reorderCaptures(
          fileIds: fileIds,
        ))
          _page(capture),
      ],
    );
  }

  @override
  Future<Result<PreviewReading, CaptureFailure>> readPreview(
    PreviewFrame frame,
  ) {
    return _guard(() async {
      final small = frame.reduced(PreviewFrame.readSide);
      final reading = await (await _engine()).findOutline(
        luma: small.luma,
        width: small.width,
        height: small.height,
        rowStride: small.rowStride,
      );
      final found = _found(reading.outline);
      return PreviewReading(
        outline: found == null
            ? null
            : turnFractions(found, frame.quarterTurns),
        dark: reading.dark,
        glare: reading.glare,
        blurred: reading.blurred,
      );
    });
  }

  @override
  Future<Result<String, CaptureFailure>> finishCard({
    required String? folderId,
    required String title,
    required PageSize paper,
    required CapturedPage front,
    required CapturedPage? back,
  }) {
    return _guard(() async {
      final document = await (await _engine())
          .createCardDocumentWithDefaultTitle(
            folderId: folderId,
            title: title,
            paper: paper == PageSize.letter ? 'letter' : 'a4',
            front: _side(front),
            back: back == null ? null : _side(back),
          );
      return document.id;
    });
  }

  static rust.ScanCardSide _side(CapturedPage page) =>
      rust.ScanCardSide(fileId: page.fileId, corners: _corners(page.detected));

  static rust.ScanCorners? _corners(PageCorners? c) => switch (c) {
    final c? => rust.ScanCorners(
      topLeftX: c.topLeft.dx,
      topLeftY: c.topLeft.dy,
      topRightX: c.topRight.dx,
      topRightY: c.topRight.dy,
      bottomRightX: c.bottomRight.dx,
      bottomRightY: c.bottomRight.dy,
      bottomLeftX: c.bottomLeft.dx,
      bottomLeftY: c.bottomLeft.dy,
    ),
    null => null,
  };

  @override
  Future<Result<String, CaptureFailure>> finish({
    required String? folderId,
    required String title,
    required List<CapturedPage> pages,
    PageLook look = PageLook.cleanColour,
    Set<int> facing = const {},
    bool rightFirst = false,
    PageSize? size,
  }) {
    return _guard(() async {
      final engine = await _engine();
      final document = await engine.createDocumentWithDefaultTitle(
        folderId: folderId,
        title: title,
        pages: _newPages(pages, look),
      );
      if (facing.isEmpty && size == null) return document.id;
      final made = (await engine.getDocument(id: document.id)).pages;
      if (size != null) {
        for (final page in made) {
          await engine.setPageSize(pageId: page.id, size: _sizeCode(size));
        }
      }
      for (final index in facing.toList()..sort((a, b) => b - a)) {
        if (index < made.length) {
          await engine.splitFacingPages(
            pageId: made[index].id,
            splitAt: 0.5,
            rightFirst: rightFirst,
          );
        }
      }
      return document.id;
    });
  }

  static String _sizeCode(PageSize size) => switch (size) {
    PageSize.a4 => 'a4',
    PageSize.letter => 'letter',
    PageSize.idCard => 'id_1',
    PageSize.passport => 'id_3',
  };

  @override
  Future<Result<String, CaptureFailure>> addToDocument({
    required String documentId,
    required List<CapturedPage> pages,
    PageLook look = PageLook.cleanColour,
  }) {
    return _guard(() async {
      final document = await (await _engine()).addCapturesToDocument(
        documentId: documentId,
        pages: _newPages(pages, look),
      );
      return document.id;
    });
  }

  static List<rust.ScanNewPage> _newPages(
    List<CapturedPage> pages,
    PageLook look,
  ) => [
    for (final page in pages)
      rust.ScanNewPage(
        fileId: page.fileId,
        corners: _corners(page.detected),
        look: switch (look) {
          PageLook.original => 'original',
          PageLook.shadowFree => 'shadow_free',
          PageLook.cleanColour => 'clean_colour',
          PageLook.greyscale => 'greyscale',
          PageLook.blackWhite => 'black_white',
          PageLook.whiteboard => 'whiteboard',
        },
        quarterTurns: 0,
      ),
  ];

  Future<Result<T, CaptureFailure>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.image.file_too_large' ||
        'scan.image.too_many_pixels' => const CaptureTooLarge(),
        'scan.image.unsupported' ||
        'scan.image.damaged' => const CaptureUnreadable(),
        'scan.image.not_found' ||
        'scan.document.not_found' ||
        'scan.page.order_not_permutation' => const CaptureNotFound(),
        final code => CaptureUnexpected(code),
      });
    }
  }
}
