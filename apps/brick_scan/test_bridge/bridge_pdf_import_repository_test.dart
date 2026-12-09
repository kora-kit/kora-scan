import 'dart:convert';
import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/pdf_import/data/bridge_pdf_import_repository.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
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

List<int> _onePagePdf() {
  const content = '0 0 1 rg 0 0 100 50 re f';
  final objects = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 100] /Contents 4 0 R >>',
    '<< /Length ${content.length} >>\nstream\n$content\nendstream',
  ];
  final out = StringBuffer('%PDF-1.7\n');
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
  }
  final xref = out.length;
  out.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final offset in offsets) {
    out.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  out.write(
    'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
    'startxref\n$xref\n%%EOF\n',
  );
  return ascii.encode(out.toString());
}

void main() {
  late Directory directory;
  late BridgePdfImportRepository pdfs;
  late Future<ScanEngine> opened;
  late BridgeDocumentRepository documents;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('brick_scan_pdf');
    final engine = ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, 7),
    );
    opened = engine;
    pdfs = BridgePdfImportRepository(() => engine);
    documents = BridgeDocumentRepository(() => engine);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('an imported PDF page is marked and cannot be recoloured', () async {
    final path = '${directory.path}/lease.pdf';
    File(path).writeAsBytesSync(_onePagePdf());
    final imported = await pdfs.importPdf(
      path: path,
      folderId: null,
      title: 'Lease',
    );
    final document = (imported as Ok<ScanDocument, PdfImportFailure>).value;
    final detail = await documents.getDocument(document.id);
    final page =
        (detail as Ok<DocumentDetail, DocumentFailure>).value.pages.single;
    expect(page.fromPdf, isTrue);
    expect(page.width, 2 * page.height);
    expect(
      await documents.setLook(page.id, PageLook.greyscale),
      isA<Err<Object?, DocumentFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<DocumentPdfPageFixed>(),
      ),
    );
  });

  test(
    'text and Markdown files become documents on the chosen paper',
    () async {
      final letter = BridgePdfImportRepository(
        () => opened,
        paper: () => ExportPaper.letter,
      );
      final cases = [
        (pdfs, 'note.txt', 'Rent is due on Monday', 841.89 / 595.276),
        (pdfs, 'note.md', '# Rent\n\n- due **Monday**', 841.89 / 595.276),
        (
          letter,
          'us.MD',
          '# Rent\n\n| a | b |\n|---|---|\n| 1 | 2 |',
          792 / 612,
        ),
      ];
      for (final (repository, name, text, ratio) in cases) {
        final path = '${directory.path}/$name';
        File(path).writeAsStringSync(text);
        final imported = await repository.importPdf(
          path: path,
          folderId: null,
          title: name,
        );
        final document = (imported as Ok<ScanDocument, PdfImportFailure>).value;
        final detail = await documents.getDocument(document.id);
        final page =
            (detail as Ok<DocumentDetail, DocumentFailure>).value.pages.single;
        expect(page.fromPdf, isTrue, reason: name);
        expect(page.height / page.width, closeTo(ratio, 0.01), reason: name);
      }
    },
  );

  test(
    'each text file that cannot be set is refused with its reason',
    () async {
      final cases = <(String, List<int>, Matcher)>[
        ('big.txt', List.filled(1024 * 1024 + 1, 97), isA<TextFileTooLarge>()),
        ('latin1.txt', [99, 97, 102, 0xE9], isA<TextFileNotText>()),
        ('blank.md', utf8.encode('  \n\n'), isA<TextFileEmpty>()),
        ('party.txt', utf8.encode('Done 😀'), isA<TextFileCharacters>()),
        ('long.txt', utf8.encode('line\n' * 31000), isA<TextFileTooLong>()),
        (
          'wide.md',
          utf8.encode('${'| a ' * 9}\n${'| - ' * 9}\n'),
          isA<TextFileTable>(),
        ),
      ];
      for (final (name, bytes, failure) in cases) {
        final path = '${directory.path}/$name';
        File(path).writeAsBytesSync(bytes);
        expect(
          await pdfs.importPdf(path: path, folderId: null, title: 'Title'),
          isA<Err<ScanDocument, PdfImportFailure>>().having(
            (e) => e.failure,
            'failure',
            failure,
          ),
          reason: name,
        );
      }
      expect(
        await pdfs.importPdf(
          path: '${directory.path}/gone.txt',
          folderId: null,
          title: 'Title',
        ),
        isA<Err<ScanDocument, PdfImportFailure>>().having(
          (e) => e.failure,
          'failure',
          isA<PdfDamaged>(),
        ),
      );
    },
  );

  test('a text file named .pdf is refused as not a PDF', () async {
    final path = '${directory.path}/note.pdf';
    File(path).writeAsStringSync('hello');
    expect(
      await pdfs.importPdf(path: path, folderId: null, title: 'Note'),
      isA<Err<ScanDocument, PdfImportFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<PdfNotSupported>(),
      ),
    );
  });
}
