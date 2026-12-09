import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/erase/data/bridge_erase_repository.dart';
import 'package:brick_scan/features/erase/domain/erase_failure.dart';
import 'package:brick_scan/features/erase/domain/erase_stroke.dart';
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

void main() {
  late Directory directory;
  late BridgeDocumentRepository documents;
  late BridgeEraseRepository erase;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_erase');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    documents = BridgeDocumentRepository(() => engine);
    erase = BridgeEraseRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('strokes kept through the bridge come back and mark the page erased, '
      'and refusals come back by name', () async {
    final image = File('${directory.path}/a.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    final created = await documents.createFromImages(
      folderId: null,
      title: 'Lease',
      imagePaths: [image.path],
    );
    final id = (created as Ok<ScanDocument, Object>).value.id;
    Future<DocumentDetail> detail() async =>
        (await documents.getDocument(id) as Ok<DocumentDetail, Object>).value;
    final pageId = (await detail()).pages.single.id;
    const strokes = [
      EraseStroke(width: 0.1, points: [(x: 0.25, y: 0.5), (x: 0.5, y: 0.5)]),
    ];
    expect(
      await erase.preview(pageId, strokes),
      isA<Ok<Object, EraseFailure>>(),
    );
    expect((await detail()).pages.single.erased, isFalse);
    expect(await erase.save(pageId, strokes), isA<Ok<void, EraseFailure>>());
    expect((await detail()).pages.single.erased, isTrue);
    final stored = await erase.strokes(pageId);
    final back = (stored as Ok<List<EraseStroke>, EraseFailure>).value.single;
    expect(back.width, 0.1);
    expect(back.points, strokes.single.points);

    Future<EraseFailure> refused(List<EraseStroke> painted) async =>
        (await erase.save(pageId, painted) as Err<void, EraseFailure>).failure;
    expect(
      await refused(const [
        EraseStroke(width: 0.5, points: [(x: 0.5, y: 0), (x: 0.5, y: 1)]),
        EraseStroke(width: 0.3, points: [(x: 0.1, y: 0), (x: 0.1, y: 1)]),
      ]),
      isA<EraseTooLarge>(),
    );
    expect(
      await refused(const [
        EraseStroke(width: 0, points: [(x: 0.5, y: 0.5)]),
      ]),
      isA<EraseInvalid>(),
    );
    final missing = await erase.save('missing', strokes);
    expect(
      (missing as Err<void, EraseFailure>).failure,
      isA<ErasePageMissing>(),
    );
  });
}
