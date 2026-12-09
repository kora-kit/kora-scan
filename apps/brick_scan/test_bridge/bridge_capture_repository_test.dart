import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/data/bridge_capture_repository.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/card_layout.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/src/rust/api/engine.dart' show ScanEngine;
import 'package:brick_scan/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

String _libraryPath() {
  final name = Platform.isMacOS
      ? 'libbrick_scan_domain.dylib'
      : Platform.isWindows
      ? 'brick_scan_domain.dll'
      : 'libbrick_scan_domain.so';
  return '../../target/debug/$name';
}

T _ok<T>(Result<T, CaptureFailure> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => throw StateError('$failure'),
};

void main() {
  late Directory directory;

  setUpAll(() async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_capture');
  });

  tearDown(() => directory.deleteSync(recursive: true));

  BridgeCaptureRepository reopen() {
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    return BridgeCaptureRepository(() => Future.value(engine));
  }

  String image(String name) {
    final file = File('${directory.path}/$name.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    return file.path;
  }

  test('captures outlive a reopen and finish as one scan', () async {
    final first = reopen();
    final taken = [
      for (final name in ['a', 'b'])
        _ok<CapturedPage>(await first.store(image(name), folderId: null)),
    ];
    final again = reopen();
    final pending = _ok<List<CapturedPage>>(await again.pending());
    expect(pending.map((p) => p.fileId), taken.map((p) => p.fileId));
    _ok<String>(
      await again.finish(folderId: null, title: 'Lease', pages: pending),
    );
    expect(_ok<List<CapturedPage>>(await again.pending()), isEmpty);
  });

  test('a removed capture can be undone until the app opens again', () async {
    final first = reopen();
    final taken = [
      for (final name in ['a', 'b'])
        _ok<CapturedPage>(await first.store(image(name), folderId: null)),
    ];
    _ok<void>(await first.remove(taken.first.fileId));
    expect(
      _ok<List<CapturedPage>>(await first.pending()).map((p) => p.fileId),
      [taken.last.fileId],
    );
    _ok<void>(await first.restore(taken.first.fileId));
    expect(
      _ok<List<CapturedPage>>(await first.pending()).map((p) => p.fileId),
      taken.map((p) => p.fileId),
    );
    _ok<void>(await first.remove(taken.first.fileId));
    final again = reopen();
    expect(
      _ok<List<CapturedPage>>(await again.pending()).map((p) => p.fileId),
      [taken.last.fileId],
    );
    expect(
      await again.restore(taken.first.fileId),
      isA<Err<void, CaptureFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<CaptureNotFound>(),
      ),
    );
  });

  test('a capture without codes reads none until it is removed', () async {
    final repository = reopen();
    final page = _ok<CapturedPage>(
      await repository.store(image('a'), folderId: null),
    );
    expect(
      _ok<List<PageCode>>(await repository.readCodes(page.fileId)),
      isEmpty,
    );
    _ok<void>(await repository.remove(page.fileId));
    expect(
      await repository.readCodes(page.fileId),
      isA<Err<List<PageCode>, CaptureFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<CaptureNotFound>(),
      ),
    );
  });

  test('a preview of a discarded capture is not found', () async {
    final repository = reopen();
    final page = _ok<CapturedPage>(
      await repository.store(image('a'), folderId: null),
    );
    _ok<void>(await repository.discard([page.fileId]));
    expect(
      await repository.preview(page.fileId, 64),
      isA<Err<Uint8List, CaptureFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<CaptureNotFound>(),
      ),
    );
  });

  test('a document made from one capture previews until it is moved to '
      'Recently deleted', () async {
    final repository = reopen();
    final page = _ok<CapturedPage>(
      await repository.store(image('a'), folderId: null),
    );
    final id = _ok<String>(
      await repository.finish(folderId: null, title: 'Receipt', pages: [page]),
    );
    final preview = _ok<Uint8List>(await repository.previewDocument(id, 64));
    expect(preview.take(2), [0xFF, 0xD8]);
    _ok<void>(await repository.moveToRecentlyDeleted(id));
    expect(
      await repository.moveToRecentlyDeleted(id),
      isA<Err<void, CaptureFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<CaptureNotFound>(),
      ),
    );
  });

  test('a card switches to one side per page and back to one sheet', () async {
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    final captures = BridgeCaptureRepository(() => Future.value(engine));
    final documents = BridgeDocumentRepository(() => Future.value(engine));
    final front = _ok<CapturedPage>(
      await captures.store(image('front'), folderId: null),
    );
    final back = _ok<CapturedPage>(
      await captures.store(image('back'), folderId: null),
    );
    final id = _ok<String>(
      await captures.finishCard(
        folderId: null,
        title: 'Licence',
        paper: PageSize.a4,
        front: front,
        back: back,
      ),
    );
    final sides = await documents.setCardLayout(
      id,
      CardLayout.sidePerPage,
      paper: PageSize.a4,
    );
    final pages = (sides as Ok<List<ScanPage>, DocumentFailure>).value;
    expect(pages, hasLength(2));
    expect(pages.map((page) => page.pageSize), everyElement(PageSize.idCard));
    expect(cardLayoutOf(pages), CardLayout.sidePerPage);
    final sheet = await documents.setCardLayout(
      id,
      CardLayout.oneSheet,
      paper: PageSize.a4,
    );
    final joined = (sheet as Ok<List<ScanPage>, DocumentFailure>).value;
    expect(joined.single.card?.back, isNotNull);
    expect(cardLayoutOf(joined), CardLayout.oneSheet);
    final detail = await documents.getDocument(id);
    expect(
      (detail as Ok<DocumentDetail, DocumentFailure>).value.document.pageCount,
      1,
    );
  });

  test(
    'a front and back become one card page whose back can be adjusted',
    () async {
      final engine = ScanEngine.open(
        databasePath: '${directory.path}/scan.db',
        key: List.filled(32, 7),
      );
      final captures = BridgeCaptureRepository(() => Future.value(engine));
      final documents = BridgeDocumentRepository(() => Future.value(engine));
      final front = _ok<CapturedPage>(
        await captures.store(image('front'), folderId: null),
      );
      final back = _ok<CapturedPage>(
        await captures.store(image('back'), folderId: null),
      );
      final id = _ok<String>(
        await captures.finishCard(
          folderId: null,
          title: 'Licence',
          paper: PageSize.letter,
          front: front,
          back: back,
        ),
      );
      final detail = await documents.getDocument(id);
      final page =
          (detail as Ok<DocumentDetail, DocumentFailure>).value.pages.single;
      expect(page.card?.paper, PageSize.letter);
      final side = page.card!.back!;
      final outside = PageCorners.wholeImage(side.width + 50, side.height + 50);
      expect(
        await documents.setBackCorners(page.id, outside),
        isA<Err<ScanPage, DocumentFailure>>().having(
          (e) => e.failure,
          'failure',
          isA<DocumentInvalidCorners>(),
        ),
      );
      final cleared = await documents.setBackCorners(page.id, null);
      expect(cleared, isA<Ok<ScanPage, DocumentFailure>>());
      final original = await documents.renderBackOriginal(page.id, 64);
      expect((original as Ok<Uint8List, DocumentFailure>).value.take(2), [
        0xFF,
        0xD8,
      ]);
      expect(_ok<List<CapturedPage>>(await captures.pending()), isEmpty);
    },
  );

  test(
    'a sideways preview frame is outlined upright in preview fractions',
    () async {
      final captures = reopen();
      const width = 640;
      const height = 480;
      final luma = Uint8List(width * height)..fillRange(0, width * height, 30);
      for (var y = 96; y < 384; y++) {
        luma.fillRange(y * width + 64, y * width + 256, 230);
      }
      final found = await captures.readPreview(
        PreviewFrame(
          luma: luma,
          width: width,
          height: height,
          rowStride: width,
          quarterTurns: 1,
        ),
      );
      final corners =
          (found as Ok<PreviewReading, CaptureFailure>).value.outline!;
      expect(corners.topLeft.dx, closeTo(0.2, 0.03));
      expect(corners.topLeft.dy, closeTo(0.1, 0.03));
      expect(corners.bottomRight.dx, closeTo(0.8, 0.03));
      expect(corners.bottomRight.dy, closeTo(0.4, 0.03));
    },
  );

  test('a session reordered through the bridge keeps its new order', () async {
    final captures = reopen();
    final taken = <String>[];
    for (final name in ['a', 'b', 'c']) {
      final stored = await captures.store(image(name), folderId: null);
      taken.add(_ok<CapturedPage>(stored).fileId);
    }
    final wanted = [taken[2], taken[0], taken[1]];
    await captures.reorder(wanted);
    final pending = _ok<List<CapturedPage>>(await reopen().pending());
    expect([for (final page in pending) page.fileId], wanted);
  });

  test('captures added to a document join it after its pages', () async {
    final captures = reopen();
    final first = _ok<CapturedPage>(
      await captures.store(image('a'), folderId: null),
    );
    final id = _ok<String>(
      await captures.finish(folderId: null, title: 'Lease', pages: [first]),
    );
    final more = [
      for (final name in ['b', 'c'])
        _ok<CapturedPage>(await captures.store(image(name), folderId: null)),
    ];
    expect(
      _ok<String>(await captures.addToDocument(documentId: id, pages: more)),
      id,
    );
    expect(_ok<List<CapturedPage>>(await reopen().pending()), isEmpty);
  });

  test('corners set on a capture outlive a reopen and bad ones change '
      'nothing', () async {
    final captures = reopen();
    final page = _ok<CapturedPage>(
      await captures.store(image('a'), folderId: null),
    );
    expect(page.width, greaterThan(0));
    final (w, h) = (page.width.toDouble(), page.height.toDouble());
    final chosen = PageCorners(
      topLeft: Offset(w * 0.25, h * 0.25),
      topRight: Offset(w * 0.75, h * 0.25),
      bottomRight: Offset(w * 0.75, h * 0.75),
      bottomLeft: Offset(w * 0.25, h * 0.75),
    );
    final saved = _ok<CapturedPage>(
      await captures.setCorners(page.fileId, chosen),
    );
    expect(saved.detected, chosen);
    final outside = chosen.copyWith(bottomRight: Offset(w * 3, h * 3));
    expect(
      await captures.setCorners(page.fileId, outside),
      isA<Err<CapturedPage, CaptureFailure>>(),
    );
    final again = reopen();
    final pending = _ok<List<CapturedPage>>(await again.pending());
    expect(pending.single.detected, chosen);
    expect(
      _ok<PageCorners?>(await again.detectEdges(page.fileId)),
      page.detected,
    );
    expect(
      await again.detectEdges('nope'),
      isA<Err<PageCorners?, CaptureFailure>>(),
    );
  });
}
