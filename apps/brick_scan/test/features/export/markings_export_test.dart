import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_harness.dart';

void main() {
  testWidgets('a PDF carries the markings unless they are switched off', (
    tester,
  ) async {
    final kept = MemoryExportRepository();
    await openExportSheet(tester, kept, ExportTargetSpy());
    await tapText(tester, exportL10n.exportShare);
    expect(kept.exports.single.markings, isTrue);

    final dropped = MemoryExportRepository();
    await openExportSheet(tester, dropped, ExportTargetSpy());
    await tapText(tester, exportL10n.exportMarkings);
    await tapText(tester, exportL10n.exportShare);
    expect(dropped.exports.single.markings, isFalse);
  });

  testWidgets('the searchable text can be left out of a PDF', (tester) async {
    final repository = MemoryExportRepository();
    await openExportSheet(tester, repository, ExportTargetSpy());
    await tapText(tester, exportL10n.exportTextLayer);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.exports.single.textLayer, isFalse);
  });
}
