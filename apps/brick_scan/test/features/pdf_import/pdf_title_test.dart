import 'package:brick_scan/features/pdf_import/domain/pdf_title.dart';
import 'package:brick_scan/features/pdf_import/domain/text_file.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a PDF is titled by its file name without the extension', () {
    expect(pdfTitle('  Lease 2026.PDF', 'Imported'), 'Lease 2026');
    expect(pdfTitle('.pdf', 'Imported'), 'Imported');
    expect(pdfTitle('${'é' * 90}.pdf', 'x').runes.length, maxPdfTitleLength);
  });

  test('text and Markdown files lose their extension too, others keep it', () {
    expect(pdfTitle('Notes.md', 'x'), 'Notes');
    expect(pdfTitle('Notes.MARKDOWN', 'x'), 'Notes');
    expect(pdfTitle('read me.txt', 'x'), 'read me');
    expect(pdfTitle('v1.2 plan.text', 'x'), 'v1.2 plan');
    expect(pdfTitle('archive.tar', 'x'), 'archive.tar');
    expect(pdfTitle('.md', 'Imported'), 'Imported');
  });

  test('a file is known as text or Markdown by its extension only', () {
    expect(textFileKind('/in/a.txt'), TextFileKind.plain);
    expect(textFileKind('/in/A.TEXT'), TextFileKind.plain);
    expect(textFileKind('/in/a.md'), TextFileKind.markdown);
    expect(textFileKind(r'C:\in\a.Markdown'), TextFileKind.markdown);
    expect(textFileKind('/in/a.pdf'), isNull);
    expect(textFileKind('/in.md/a'), isNull);
    expect(textFileKind('/in/a.'), isNull);
    expect(textFileKind('/in/txt'), isNull);
    expect(fileExtension('/in/a.tar.GZ'), 'gz');
  });
}
