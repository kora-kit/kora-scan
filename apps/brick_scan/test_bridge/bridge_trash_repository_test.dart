import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/trash/data/bridge_trash_repository.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/features/trash/domain/trash_failure.dart';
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
  late BridgeTrashRepository trash;

  setUpAll(() async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_trash');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    documents = BridgeDocumentRepository(() => engine);
    trash = BridgeTrashRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('a deleted scan waits in Recently deleted and comes back', () async {
    final image = File('${directory.path}/a.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    final created = await documents.createFromImages(
      folderId: null,
      title: 'Lease',
      imagePaths: [image.path],
    );
    final id = (created as Ok<ScanDocument, DocumentFailure>).value.id;
    await documents.deleteDocument(id);
    final listed = await trash.list();
    final items = (listed as Ok<List<DeletedScan>, TrashFailure>).value;
    expect(items.single.document.title, 'Lease');
    expect(items.single.daysLeft, keepDeletedDays);
    final restored = await trash.restore(id);
    expect(
      (restored as Ok<RestoredScan, TrashFailure>).value.folderMissing,
      isFalse,
    );
    expect(await trash.restore(id), isA<Err<RestoredScan, TrashFailure>>());
    final back = await documents.listDocuments(null);
    expect(
      (back as Ok<List<ScanDocument>, DocumentFailure>).value,
      hasLength(1),
    );
  });
}
