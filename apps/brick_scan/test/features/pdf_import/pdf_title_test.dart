import 'package:brick_scan/features/pdf_import/domain/pdf_title.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a PDF is titled by its file name without the extension', () {
    expect(pdfTitle('  Lease 2026.PDF', 'Imported'), 'Lease 2026');
    expect(pdfTitle('.pdf', 'Imported'), 'Imported');
    expect(pdfTitle('${'é' * 90}.pdf', 'x').runes.length, maxPdfTitleLength);
  });
}
