import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/redact/data/bridge_redact_repository.dart';
import 'package:brick_scan/features/redact/domain/redact_box.dart';
import 'package:brick_scan/features/redact/domain/redact_failure.dart';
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
  late BridgeRedactRepository redact;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_redact');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    documents = BridgeDocumentRepository(() => engine);
    redact = BridgeRedactRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test(
    'redacting makes a new document and refusals come back by name',
    () async {
      final image = File('${directory.path}/a.png')
        ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
      final created = await documents.createFromImages(
        folderId: null,
        title: 'Lease',
        imagePaths: [image.path],
      );
      final lease = (created as Ok<ScanDocument, Object>).value;
      final detail = await documents.getDocument(lease.id);
      final pageId =
          (detail as Ok<DocumentDetail, Object>).value.pages.single.id;
      final made = await redact.redact(
        ticket: await redact.newTicket(),
        documentId: lease.id,
        boxes: [RedactBox.centred(pageId)],
        title: 'Lease (redacted)',
      );
      final copy = (made as Ok<ScanDocument, RedactFailure>).value;
      expect(copy.id, isNot(lease.id));
      expect(copy.title, 'Lease (redacted)');
      expect(await documents.getDocument(lease.id), isA<Ok<Object, Object>>());
      Future<RedactFailure> refused(List<RedactBox> boxes) async {
        final result = await redact.redact(
          ticket: await redact.newTicket(),
          documentId: lease.id,
          boxes: boxes,
          title: 'Lease (redacted)',
        );
        return (result as Err<ScanDocument, RedactFailure>).failure;
      }

      expect(await refused([]), isA<RedactNothingBoxed>());
      expect(
        await refused([
          RedactBox(pageId: pageId, x: 0.9, y: 0.1, width: 0.3, height: 0.1),
        ]),
        isA<RedactBoxOutOfPage>(),
      );
      expect(
        await refused([
          RedactBox(pageId: pageId, x: 0.1, y: 0.1, width: 0.3, height: 0.001),
        ]),
        isA<RedactBoxTooSmall>(),
      );
      expect(
        await refused([RedactBox.centred('missing')]),
        isA<RedactDocumentMissing>(),
      );
    },
  );
}
