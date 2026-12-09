import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_harness.dart';

Future<void> _tapExport(WidgetTester tester) async {
  await tester.ensureVisible(find.text(exportL10n.exportAction));
  await tester.tap(find.text(exportL10n.exportAction));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a PDF carries the markings unless they are switched off', (
    tester,
  ) async {
    final kept = MemoryExportRepository();
    await openExportSheet(tester, kept, ExportTargetSpy());
    await _tapExport(tester);
    expect(kept.exports.single.markings, isTrue);

    final dropped = MemoryExportRepository();
    await openExportSheet(tester, dropped, ExportTargetSpy());
    await tester.ensureVisible(find.text(exportL10n.exportMarkings));
    await tester.tap(find.text(exportL10n.exportMarkings));
    await tester.pumpAndSettle();
    await _tapExport(tester);
    expect(dropped.exports.single.markings, isFalse);
  });
}
