import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/presentation/export_failure_text.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_harness.dart';

Future<void> _watermark(WidgetTester tester, String text) async {
  await tapText(tester, exportL10n.exportWatermarkRow);
  await typeInto(tester, exportL10n.exportWatermark, text);
}

void main() {
  testWidgets('no watermark is sent unless one was typed', (tester) async {
    final repository = MemoryExportRepository();
    await openExportSheet(tester, repository, ExportTargetSpy());
    expect(find.text(exportL10n.exportWatermarkNone), findsOneWidget);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.exports.single.watermark, isNull);
  });

  testWidgets('typed watermark text goes with the export, trimmed', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    await openExportSheet(tester, repository, ExportTargetSpy());
    await _watermark(tester, '  Copy for Ana  ');
    expect(
      find.bySemanticsLabel(exportL10n.exportWatermarkPreview(1)),
      findsOneWidget,
    );
    await tapText(tester, exportL10n.exportDone);
    expect(find.text('Copy for Ana'), findsOneWidget);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.exports.single.watermark, 'Copy for Ana');
  });

  testWidgets('an overlong watermark cannot be used and says why', (
    tester,
  ) async {
    await openExportSheet(tester, MemoryExportRepository(), ExportTargetSpy());
    await _watermark(tester, 'x' * 61);
    expect(find.text(exportL10n.exportWatermarkTooLong), findsOneWidget);
    await tapText(tester, exportL10n.exportDone);
    expect(find.text(exportL10n.exportWatermark), findsOneWidget);
  });

  testWidgets('a watermark the engine cannot draw is explained', (
    tester,
  ) async {
    final target = ExportTargetSpy();
    await openExportSheet(
      tester,
      MemoryExportRepository(failure: const ExportWatermarkText()),
      target,
    );
    await _watermark(tester, '機密');
    await tapText(tester, exportL10n.exportDone);
    await tapText(tester, exportL10n.exportShare);
    expect(
      find.text(exportL10n.exportFailure(const ExportWatermarkText())),
      findsOneWidget,
    );
    expect(target.shared, isEmpty);
  });
}
