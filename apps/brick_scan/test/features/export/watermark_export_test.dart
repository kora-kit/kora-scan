import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/presentation/export_failure_text.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_harness.dart';

Future<void> _watermark(WidgetTester tester, String text) async {
  await tester.enterText(
    find.ancestor(
      of: find.text(exportL10n.exportWatermark),
      matching: find.byType(BrickInput),
    ),
    text,
  );
  await tester.pumpAndSettle();
}

Future<void> _tapExport(WidgetTester tester) async {
  await tester.ensureVisible(find.text(exportL10n.exportAction));
  await tester.tap(find.text(exportL10n.exportAction));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no watermark is sent unless one was typed', (tester) async {
    final repository = MemoryExportRepository();
    await openExportSheet(tester, repository, ExportTargetSpy());
    await _watermark(tester, '   ');
    await _tapExport(tester);
    expect(repository.exports.single.watermark, isNull);
  });

  testWidgets('typed watermark text goes with the export, trimmed', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    await openExportSheet(tester, repository, ExportTargetSpy());
    await _watermark(tester, ' Copy for Okapi Ltd ');
    await _tapExport(tester);
    expect(repository.exports.single.watermark, 'Copy for Okapi Ltd');
  });

  testWidgets('an overlong watermark blocks the export and says why', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    await openExportSheet(tester, repository, ExportTargetSpy());
    await _watermark(tester, 'x' * 61);
    expect(find.text(exportL10n.exportWatermarkTooLong), findsOneWidget);
    await _tapExport(tester);
    expect(repository.exports, isEmpty);
  });

  testWidgets('a watermark the engine cannot draw is explained', (
    tester,
  ) async {
    final repository = MemoryExportRepository(
      failure: const ExportWatermarkText(),
    );
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await _watermark(tester, '機密');
    await _tapExport(tester);
    expect(
      find.text(exportL10n.exportFailure(const ExportWatermarkText())),
      findsOneWidget,
    );
    expect(target.shared, isEmpty);
  });
}
