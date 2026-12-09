import 'package:brick_scan/features/export/domain/export_file_name.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a title becomes a file name without path or reserved characters', () {
    expect(exportFileName('Lease 2026', 'pdf'), 'Lease 2026.pdf');
    expect(exportFileName('../a/b:c*?', 'pdf'), 'a b c.pdf');
    expect(exportFileName('  \n ', 'pdf'), 'scan.pdf');
    expect(exportFileName('é' * 200, 'pdf'), '${'é' * 80}.pdf');
  });

  test('letter regions default to US Letter and others to A4', () {
    expect(ExportPaper.defaultFor('US'), ExportPaper.letter);
    expect(ExportPaper.defaultFor('ca'), ExportPaper.letter);
    expect(ExportPaper.defaultFor('FR'), ExportPaper.a4);
    expect(ExportPaper.defaultFor(null), ExportPaper.a4);
  });
}
