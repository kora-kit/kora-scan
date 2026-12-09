import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/print/data/bridge_print_repository.dart';
import 'package:brick_scan/features/print/domain/print_failure.dart';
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
  late BridgePrintRepository printing;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_print');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    documents = BridgeDocumentRepository(() => engine);
    printing = BridgePrintRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('prepared pages are handed over once as a PDF', () async {
    final image = File('${directory.path}/a.png')
      ..writeAsBytesSync(MemoryDocumentRepository.blankPage);
    final created = await documents.createFromImages(
      folderId: null,
      title: 'Lease',
      imagePaths: [image.path],
    );
    final lease = (created as Ok<ScanDocument, Object>).value;
    final prepared = await printing.prepare(
      ticket: await printing.newTicket(),
      documentId: lease.id,
      paper: ExportPaper.a4,
    );
    final fileId = (prepared as Ok<String, PrintFailure>).value;
    final taken = await printing.take(fileId);
    final pdf = (taken as Ok<Uint8List, PrintFailure>).value;
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
    expect(
      await printing.take(fileId),
      isA<Err<Uint8List, PrintFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<PrintNotPrepared>(),
      ),
    );
    final missing = await printing.prepare(
      ticket: await printing.newTicket(),
      documentId: 'nope',
      paper: ExportPaper.a4,
    );
    expect(
      (missing as Err<String, PrintFailure>).failure,
      isA<PrintDocumentMissing>(),
    );
  });
}
