import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/data/bridge_capture_repository.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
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
}
