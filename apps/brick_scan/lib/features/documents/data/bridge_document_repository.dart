import 'dart:typed_data';
import 'dart:ui';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:brick_scan/features/documents/domain/card_layout.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/document_repository.dart';
import 'package:brick_scan/features/documents/domain/look_preview.dart';
import 'package:brick_scan/features/documents/domain/page_card.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/page_trim.dart';
import 'package:brick_scan/features/documents/domain/picture_converter.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/finish.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

class BridgeDocumentRepository implements DocumentRepository {
  const new(this._engine, {this._pictures = const KeepPictures()});

  final Future<rust.ScanEngine> Function() _engine;
  final PictureConverter _pictures;

  @override
  Future<Result<List<ScanDocument>, DocumentFailure>> listDocuments(
    String? folderId,
  ) {
    return _guard(() async {
      final documents = await (await _engine()).listDocuments(
        folderId: folderId,
      );
      return documents.map(documentFromRust).toList(growable: false);
    });
  }

  @override
  Future<Result<ScanDocument, DocumentFailure>> createFromImages({
    required String? folderId,
    required String title,
    required List<String> imagePaths,
  }) {
    return _guard(() async {
      final engine = await _engine();
      return documentFromRust(
        await engine.createDocumentWithDefaultTitle(
          folderId: folderId,
          title: title,
          pages: await _wholePages(engine, imagePaths),
        ),
      );
    });
  }

  @override
  Future<Result<ScanDocument, DocumentFailure>> addImages({
    required String documentId,
    required List<String> imagePaths,
  }) {
    return _guard(() async {
      final engine = await _engine();
      return documentFromRust(
        await engine.addCapturesToDocument(
          documentId: documentId,
          pages: await _wholePages(engine, imagePaths),
        ),
      );
    });
  }

  Future<List<rust.ScanNewPage>> _wholePages(
    rust.ScanEngine engine,
    List<String> imagePaths,
  ) async {
    final pages = <rust.ScanNewPage>[];
    for (final path in imagePaths) {
      final picture = await _pictures.readable(path);
      final rust.ScanImportedImage image;
      try {
        image = await engine.importImage(path: picture.path);
      } finally {
        await _pictures.release(picture);
      }
      pages.add(
        rust.ScanNewPage(
          fileId: image.fileId,
          look: _lookCode(PageLook.original),
          quarterTurns: 0,
        ),
      );
    }
    return pages;
  }

  @override
  Future<Result<DocumentDetail, DocumentFailure>> getDocument(String id) {
    return _guard(() async {
      final detail = await (await _engine()).getDocument(id: id);
      return DocumentDetail(
        document: documentFromRust(detail.document),
        pages: detail.pages.map(_page).toList(growable: false),
      );
    });
  }

  @override
  Future<Result<ScanDocument, DocumentFailure>> renameDocument(
    String id,
    String title,
  ) {
    return _guard(() async {
      return documentFromRust(
        await (await _engine()).renameDocument(id: id, title: title),
      );
    });
  }

  @override
  Future<Result<void, DocumentFailure>> deleteDocument(String id) {
    return _guard(() async => await (await _engine()).deleteDocument(id: id));
  }

  @override
  Future<Result<ScanPage, DocumentFailure>> setLook(
    String pageId,
    PageLook look,
  ) {
    return _guard(() async {
      return _page(
        await (await _engine()).setLook(pageId: pageId, look: _lookCode(look)),
      );
    });
  }

  @override
  Future<Result<ScanPage, DocumentFailure>> setPageSize(
    String pageId,
    PageSize? size,
  ) {
    return _guard(() async {
      return _page(
        await (await _engine()).setPageSize(
          pageId: pageId,
          size: switch (size) {
            final size? => _sizeCode(size),
            null => null,
          },
        ),
      );
    });
  }

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> splitFacingPages(
    String pageId, {
    required double splitAt,
    required bool rightFirst,
  }) {
    return _guard(() async {
      final pages = await (await _engine()).splitFacingPages(
        pageId: pageId,
        splitAt: splitAt,
        rightFirst: rightFirst,
      );
      return pages.map(_page).toList();
    });
  }

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> setCardLayout(
    String documentId,
    CardLayout layout, {
    required PageSize paper,
  }) {
    return _guard(() async {
      final pages = await (await _engine()).setCardLayout(
        documentId: documentId,
        sidePerPage: layout == CardLayout.sidePerPage,
        paper: _sizeCode(paper),
      );
      return pages.map(_page).toList();
    });
  }

  @override
  Future<Result<List<PageCode>, DocumentFailure>> readCodes(String pageId) {
    return _guard(() async {
      final codes = await (await _engine()).readCodes(pageId: pageId);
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
  Future<Result<ScanPage, DocumentFailure>> rotatePage(
    String pageId, {
    int quarterTurns = 1,
  }) {
    return _guard(() async {
      return _page(
        await (await _engine()).rotatePage(
          pageId: pageId,
          quarterTurns: quarterTurns % 4,
        ),
      );
    });
  }

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> rotatePages(
    String documentId,
    List<String> pageIds, {
    required int quarterTurns,
  }) {
    return _guard(() async {
      final pages = await (await _engine()).rotatePages(
        documentId: documentId,
        pageIds: pageIds,
        quarterTurns: quarterTurns % 4,
      );
      return pages.map(_page).toList(growable: false);
    });
  }

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> reorderPages(
    String documentId,
    List<String> pageIds,
  ) {
    return _guard(() async {
      final pages = await (await _engine()).reorderPages(
        documentId: documentId,
        pageIds: pageIds,
      );
      return pages.map(_page).toList(growable: false);
    });
  }

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> deletePage(
    String documentId,
    String pageId,
  ) {
    return _guard(() async {
      final pages = await (await _engine()).deletePage(
        documentId: documentId,
        pageId: pageId,
      );
      return pages.map(_page).toList(growable: false);
    });
  }

  @override
  Future<Result<Uint8List, DocumentFailure>> renderPage(
    String pageId,
    int maxSide,
  ) {
    return _guard(
      () async =>
          await (await _engine()).renderPage(pageId: pageId, maxSide: maxSide),
    );
  }

  @override
  Future<Result<Uint8List, DocumentFailure>> renderOriginal(
    String pageId,
    int maxSide,
  ) {
    return _guard(
      () async => await (await _engine()).renderOriginal(
        pageId: pageId,
        maxSide: maxSide,
      ),
    );
  }

  @override
  Future<Result<Uint8List, DocumentFailure>> renderBackOriginal(
    String pageId,
    int maxSide,
  ) {
    return _guard(
      () async => await (await _engine()).renderBackOriginal(
        pageId: pageId,
        maxSide: maxSide,
      ),
    );
  }

  @override
  Future<Result<PageCorners?, DocumentFailure>> detectBackEdges(String pageId) {
    return _guard(() async {
      final corners = await (await _engine()).detectBackEdges(pageId: pageId);
      return corners == null ? null : _corners(corners);
    });
  }

  @override
  Future<Result<ScanPage, DocumentFailure>> setBackCorners(
    String pageId,
    PageCorners? corners,
  ) {
    return _guard(() async {
      final page = await (await _engine()).setBackCorners(
        pageId: pageId,
        corners: corners == null ? null : _scanCorners(corners),
      );
      return _page(page);
    });
  }

  @override
  Future<Result<PageCorners?, DocumentFailure>> detectEdges(String pageId) {
    return _guard(() async {
      final found = await (await _engine()).detectEdges(pageId: pageId);
      return found == null ? null : _corners(found);
    });
  }

  @override
  Future<Result<ScanPage, DocumentFailure>> setCorners(
    String pageId,
    PageCorners? corners,
  ) {
    return _guard(() async {
      return _page(
        await (await _engine()).setCorners(
          pageId: pageId,
          corners: corners == null ? null : _scanCorners(corners),
        ),
      );
    });
  }

  @override
  CornerProblem? cornerProblem(int width, int height, PageCorners corners) {
    final problem = rust.ScanEngine.cornerProblem(
      width: width,
      height: height,
      corners: _scanCorners(corners),
    );
    return switch (problem) {
      null => null,
      'not_convex' => CornerProblem.notConvex,
      'too_small' => CornerProblem.tooSmall,
      _ => CornerProblem.outsideImage,
    };
  }

  @override
  Future<Result<ScanPage, DocumentFailure>> setAdjustments(
    String pageId, {
    required int brightness,
    required int contrast,
  }) {
    return _guard(() async {
      return _page(
        await (await _engine()).setPageAdjustments(
          pageId: pageId,
          brightness: brightness,
          contrast: contrast,
        ),
      );
    });
  }

  @override
  Future<Result<List<ScanPage>, DocumentFailure>> setDocumentAdjustments(
    String documentId, {
    required int brightness,
    required int contrast,
  }) {
    return _guard(() async {
      final pages = await (await _engine()).setDocumentAdjustments(
        documentId: documentId,
        brightness: brightness,
        contrast: contrast,
      );
      return pages.map(_page).toList(growable: false);
    });
  }

  @override
  Future<Result<LookPreview, DocumentFailure>> previewLook(
    String pageId, {
    required PageLook look,
    required int maxSide,
    LookAdjustment? adjustment,
  }) {
    return _guard(() async {
      final engine = await _engine();
      final preview = adjustment == null
          ? await engine.previewPageLookBase(
              pageId: pageId,
              look: _lookCode(look),
              maxSide: maxSide,
            )
          : await engine.previewPageLook(
              pageId: pageId,
              look: _lookCode(look),
              brightness: adjustment.brightness,
              contrast: adjustment.contrast,
              maxSide: maxSide,
            );
      return LookPreview(
        look: look,
        image: preview.image,
        adjustment: adjustment,
        inkThreshold: preview.inkThreshold,
      );
    });
  }

  @override
  Future<Result<ScanPage, DocumentFailure>> setTrim(
    String pageId,
    PageTrim? trim,
  ) {
    return _guard(() async {
      return _page(
        await (await _engine()).setTrim(
          pageId: pageId,
          trim: trim == null ? null : _scanTrim(trim),
        ),
      );
    });
  }

  @override
  Future<Result<Uint8List, DocumentFailure>> renderUntrimmed(
    String pageId,
    int maxSide,
  ) {
    return _guard(
      () async => await (await _engine()).renderPageUntrimmed(
        pageId: pageId,
        maxSide: maxSide,
      ),
    );
  }

  @override
  TrimProblem? trimProblem({
    required int width,
    required int height,
    required PageCorners? corners,
    required PageTrim trim,
  }) {
    final problem = rust.ScanEngine.trimProblem(
      width: width,
      height: height,
      corners: corners == null ? null : _scanCorners(corners),
      trim: _scanTrim(trim),
    );
    return switch (problem) {
      null => null,
      'too_small' => TrimProblem.tooSmall,
      _ => TrimProblem.outsidePage,
    };
  }

  static rust.ScanTrim _scanTrim(PageTrim trim) => rust.ScanTrim(
    x: trim.x,
    y: trim.y,
    width: trim.width,
    height: trim.height,
  );

  static PageCorners _corners(rust.ScanCorners c) => PageCorners(
    topLeft: Offset(c.topLeftX, c.topLeftY),
    topRight: Offset(c.topRightX, c.topRightY),
    bottomRight: Offset(c.bottomRightX, c.bottomRightY),
    bottomLeft: Offset(c.bottomLeftX, c.bottomLeftY),
  );

  static rust.ScanCorners _scanCorners(PageCorners c) => rust.ScanCorners(
    topLeftX: c.topLeft.dx,
    topLeftY: c.topLeft.dy,
    topRightX: c.topRight.dx,
    topRightY: c.topRight.dy,
    bottomRightX: c.bottomRight.dx,
    bottomRightY: c.bottomRight.dy,
    bottomLeftX: c.bottomLeft.dx,
    bottomLeftY: c.bottomLeft.dy,
  );

  Future<Result<T, DocumentFailure>> _guard<T>(
    Future<T> Function() call,
  ) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(_failure(failure.code));
    }
  }

  static ScanDocument documentFromRust(rust.ScanDocument document) =>
      ScanDocument(
        id: document.id,
        folderId: document.folderId,
        title: document.title,
        pageCount: document.pageCount,
        changedAt: DateTime.fromMillisecondsSinceEpoch(
          document.changedAt * Duration.millisecondsPerSecond,
          isUtc: true,
        ),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          document.createdAt * Duration.millisecondsPerSecond,
          isUtc: true,
        ),
        pinnedAt: switch (document.pinnedAt) {
          final at? => DateTime.fromMillisecondsSinceEpoch(
            at * Duration.millisecondsPerSecond,
            isUtc: true,
          ),
          null => null,
        },
        titleIsDefault: document.titleIsDefault,
      );

  static ScanPage _page(rust.ScanPage page) => ScanPage(
    id: page.id,
    position: page.position,
    width: page.width,
    height: page.height,
    corners: switch (page.corners) {
      final corners? => _corners(corners),
      null => null,
    },
    look: _look(page.look),
    quarterTurns: page.quarterTurns,
    fromPdf: page.fromPdf,
    erased: page.erased,
    flattened: page.flattened,
    brightness: page.brightness,
    contrast: page.contrast,
    trim: switch (page.trim) {
      final trim? => PageTrim(
        x: trim.x,
        y: trim.y,
        width: trim.width,
        height: trim.height,
      ),
      null => null,
    },
    pageSize: switch (page.pageSize) {
      final code? => _size(code),
      null => null,
    },
    card: switch (page.card) {
      final card? => PageCard(
        paper: _size(card.paper) ?? PageSize.a4,
        back: switch (card.back) {
          final back? => CardBack(
            width: back.width,
            height: back.height,
            corners: switch (back.corners) {
              final corners? => _corners(corners),
              null => null,
            },
          ),
          null => null,
        },
      ),
      null => null,
    },
  );

  static PageSize? _size(String code) => switch (code) {
    'a4' => PageSize.a4,
    'letter' => PageSize.letter,
    'id_1' => PageSize.idCard,
    'id_3' => PageSize.passport,
    _ => null,
  };

  static String _sizeCode(PageSize size) => switch (size) {
    PageSize.a4 => 'a4',
    PageSize.letter => 'letter',
    PageSize.idCard => 'id_1',
    PageSize.passport => 'id_3',
  };

  static PageLook _look(String code) => switch (code) {
    'shadow_free' => PageLook.shadowFree,
    'clean_colour' => PageLook.cleanColour,
    'greyscale' => PageLook.greyscale,
    'black_white' => PageLook.blackWhite,
    'whiteboard' => PageLook.whiteboard,
    _ => PageLook.original,
  };

  static String _lookCode(PageLook look) => switch (look) {
    PageLook.original => 'original',
    PageLook.shadowFree => 'shadow_free',
    PageLook.cleanColour => 'clean_colour',
    PageLook.greyscale => 'greyscale',
    PageLook.blackWhite => 'black_white',
    PageLook.whiteboard => 'whiteboard',
  };

  static DocumentFailure _failure(String code) => switch (code) {
    'scan.document.not_found' => const DocumentNotFound(),
    'scan.folder.not_found' => const DocumentFolderNotFound(),
    'scan.page.not_found' => const DocumentPageNotFound(),
    'scan.document.invalid_title' => const DocumentInvalidTitle(),
    'scan.document.too_many_pages' => const DocumentTooManyPages(),
    'scan.page.last_page' => const DocumentLastPage(),
    'scan.page.invalid_corners' => const DocumentInvalidCorners(),
    'scan.page.imported_pdf' => const DocumentPdfPageFixed(),
    'scan.page.trim_too_small' => const DocumentTrimTooSmall(),
    'scan.page.invalid_trim' => const DocumentInvalidTrim(),
    'scan.image.file_too_large' ||
    'scan.image.too_many_pixels' => const DocumentImageTooLarge(),
    'scan.image.not_found' ||
    'scan.image.unsupported' ||
    'scan.image.damaged' => const DocumentImageUnreadable(),
    _ => DocumentUnexpected(code),
  };
}
