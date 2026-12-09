import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/data/bridge_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_repository.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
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
  late BridgeExportRepository exports;
  late String documentId;

  setUpAll(() async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('brick_scan_export');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    final images = [
      for (final name in ['a', 'b'])
        (File(
          '${directory.path}/$name.png',
        )..writeAsBytesSync(MemoryDocumentRepository.blankPage)).path,
    ];
    final created = await BridgeDocumentRepository(() => engine)
        .createFromImages(folderId: null, title: 'Lease', imagePaths: images);
    documentId = switch (created) {
      Ok<ScanDocument, DocumentFailure>(:final value) => value.id,
      Err(:final failure) => throw StateError('$failure'),
    };
    exports = BridgeExportRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('text and Word files are written and count unread pages', () async {
    final plain = '${directory.path}/lease.txt';
    final text = await exports.exportText(
      ticket: await exports.newTicket(),
      documentId: documentId,
      kind: TextFileKind.plain,
      destination: plain,
      pageMarker: 'Page {page}',
      withImages: false,
    );
    expect((text as Ok<MadeText, ExportFailure>).value, (
      pageCount: 2,
      unreadPages: 2,
    ));
    expect(File(plain).readAsStringSync(), 'Page 1\n\nPage 2\n');

    final word = '${directory.path}/lease.docx';
    final made = await exports.exportText(
      ticket: await exports.newTicket(),
      documentId: documentId,
      kind: TextFileKind.word,
      destination: word,
      pageMarker: '',
      withImages: true,
    );
    expect(made, isA<Ok<MadeText, ExportFailure>>());
    expect(File(word).readAsBytesSync().sublist(0, 2), [0x50, 0x4B]);
  });

  test('an exported PDF is written with one page per page', () async {
    final out = '${directory.path}/lease.pdf';
    final result = await exports.exportPdf(
      ticket: await exports.newTicket(),
      documentId: documentId,
      paper: ExportPaper.a4,
      destination: out,
    );
    final made = (result as Ok<MadePdf, ExportFailure>).value;
    expect(made.pageCount, 2);
    expect(made.byteSize, File(out).lengthSync());
    expect(made.overTarget, isFalse);
    expect(String.fromCharCodes(File(out).readAsBytesSync().take(5)), '%PDF-');
  });

  test('a size limit is passed through and a useless one is refused', () async {
    final out = '${directory.path}/small.pdf';
    final refused = await exports.exportPdf(
      ticket: await exports.newTicket(),
      documentId: documentId,
      paper: ExportPaper.a4,
      destination: out,
      targetBytes: 1000,
    );
    expect(
      refused,
      isA<Err<MadePdf, ExportFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<ExportTargetTooSmall>(),
      ),
    );
    final made = await exports.exportPdf(
      ticket: await exports.newTicket(),
      documentId: documentId,
      paper: ExportPaper.a4,
      destination: out,
      targetBytes: 20000000,
    );
    expect((made as Ok<MadePdf, ExportFailure>).value.overTarget, isFalse);
    expect(File(out).lengthSync(), lessThanOrEqualTo(20000000));
  });

  test('image export writes one file per page in the folder', () async {
    final folder = Directory('${directory.path}/images')..createSync();
    final result = await exports.exportImages(
      ticket: await exports.newTicket(),
      documentId: documentId,
      format: ImageFileFormat.png,
      folder: folder.path,
      baseName: 'Lease',
    );
    final paths = switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw StateError('$failure'),
    };
    expect(paths.map((p) => p.split('/').last), ['Lease 1.png', 'Lease 2.png']);
    expect(paths.every((p) => File(p).existsSync()), isTrue);
  });

  test('a stopped export reports cancelled and writes nothing', () async {
    final out = '${directory.path}/lease.pdf';
    final ticket = await exports.newTicket();
    await exports.cancel(ticket);
    final result = await exports.exportPdf(
      ticket: ticket,
      documentId: documentId,
      paper: ExportPaper.a4,
      destination: out,
    );
    expect(
      result,
      isA<Err<MadePdf, ExportFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<ExportCancelled>(),
      ),
    );
    expect(File(out).existsSync(), isFalse);
  });

  test(
    'a protected export is not a readable PDF without its password',
    () async {
      final out = '${directory.path}/locked.pdf';
      final made = await exports.exportPdf(
        ticket: await exports.newTicket(),
        documentId: documentId,
        paper: ExportPaper.a4,
        destination: out,
        password: 'tulip-7',
      );
      expect(made, isA<Ok<MadePdf, ExportFailure>>());
      final text = String.fromCharCodes(File(out).readAsBytesSync());
      expect(text, contains('/Encrypt'));
      expect(text, isNot(contains('tulip-7')));
      final refused = await exports.exportPdf(
        ticket: await exports.newTicket(),
        documentId: documentId,
        paper: ExportPaper.a4,
        destination: '${directory.path}/open.pdf',
        password: '',
      );
      expect(
        refused,
        isA<Err<MadePdf, ExportFailure>>().having(
          (e) => e.failure,
          'failure',
          isA<ExportBadPassword>(),
        ),
      );
      expect(File('${directory.path}/open.pdf').existsSync(), isFalse);
    },
  );

  test('a watermark is written into the PDF or refused by name', () async {
    final out = '${directory.path}/marked.pdf';
    final made = await exports.exportPdf(
      ticket: await exports.newTicket(),
      documentId: documentId,
      paper: ExportPaper.a4,
      destination: out,
      watermark: 'DRAFT',
    );
    final plain = await exports.exportPdf(
      ticket: await exports.newTicket(),
      documentId: documentId,
      paper: ExportPaper.a4,
      destination: '${directory.path}/plain.pdf',
    );
    expect(
      (made as Ok<MadePdf, ExportFailure>).value.byteSize,
      greaterThan((plain as Ok<MadePdf, ExportFailure>).value.byteSize),
    );
    final refused = await exports.exportPdf(
      ticket: await exports.newTicket(),
      documentId: documentId,
      paper: ExportPaper.a4,
      destination: '${directory.path}/none.pdf',
      watermark: '機密',
    );
    expect(
      refused,
      isA<Err<MadePdf, ExportFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<ExportWatermarkText>(),
      ),
    );
  });
}
