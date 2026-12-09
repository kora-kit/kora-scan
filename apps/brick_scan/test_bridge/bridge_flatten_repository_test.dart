import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/flatten/data/bridge_flatten_repository.dart';
import 'package:brick_scan/features/flatten/domain/flatten_failure.dart';
import 'package:brick_scan/features/flatten/domain/flatten_repository.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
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
  late BridgeFlattenRepository flatten;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_flatten');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    documents = BridgeDocumentRepository(() => engine);
    flatten = BridgeFlattenRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('a page with nothing to go by is refused by name, alone and in a '
      'whole document, and the page stays unflattened', () async {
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
    expect(await flatten.current(pageId), isA<Ok<SignPage, FlattenFailure>>());
    final tried = await flatten.preview(pageId);
    expect(
      (tried as Err<SignPage, FlattenFailure>).failure,
      isA<FlattenNothingToGoBy>(),
    );
    final kept = await flatten.setPage(pageId, on: true);
    expect(
      (kept as Err<void, FlattenFailure>).failure,
      isA<FlattenNothingToGoBy>(),
    );
    final all = await flatten.setDocument(
      ticket: await flatten.newTicket(),
      documentId: id,
      on: true,
    );
    final report = (all as Ok<FlattenReport, FlattenFailure>).value;
    expect(report.flattened, isEmpty);
    expect(report.refused, [pageId]);
    expect(report.cancelled, isFalse);
    expect((await detail()).pages.single.flattened, isFalse);
    expect(
      await flatten.setPage(pageId, on: false),
      isA<Ok<void, FlattenFailure>>(),
    );
    final missing = await flatten.setDocument(
      ticket: await flatten.newTicket(),
      documentId: 'missing',
      on: true,
    );
    expect(
      (missing as Err<FlattenReport, FlattenFailure>).failure,
      isA<FlattenDocumentMissing>(),
    );
  });
}
