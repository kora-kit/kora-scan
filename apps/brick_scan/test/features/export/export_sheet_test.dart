import 'dart:async';

import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'export_harness.dart';

void main() {
  testWidgets(
    'an export is shared as a PDF named from the title, then removed',
    (tester) async {
      final repository = MemoryExportRepository(pageCount: 3);
      final target = ExportTargetSpy();
      await openExportSheet(tester, repository, target);
      await tester.tap(find.text(exportL10n.exportPaperLetter));
      await tester.tap(find.text(exportL10n.exportAction));
      await tester.pumpAndSettle();
      expect(repository.exports.single.paper, ExportPaper.letter);
      expect(target.shared.single.$1, ['/private/Lease 2026.pdf']);
      expect(target.shared.single.$2, 'application/pdf');
      expect(target.released, ['/private']);
      expect(find.text(exportL10n.exportTitle), findsNothing);
    },
  );

  testWidgets('images are shared as one file per page in the chosen format', (
    tester,
  ) async {
    final repository = MemoryExportRepository(pageCount: 2);
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tester.tap(find.text(exportL10n.exportKindImages));
    await tester.pump();
    await tester.tap(find.text(exportL10n.exportFormatPng));
    await tester.tap(find.text(exportL10n.exportAction));
    await tester.pumpAndSettle();
    expect(repository.imageExports.single.format, ImageFileFormat.png);
    expect(target.shared.single.$1, [
      '/private/Lease 2026 1.png',
      '/private/Lease 2026 2.png',
    ]);
    expect(target.shared.single.$2, 'image/png');
    expect(target.released, ['/private']);
  });

  testWidgets('the paper defaults to the region of the device', (tester) async {
    final repository = MemoryExportRepository();
    await openExportSheet(
      tester,
      repository,
      ExportTargetSpy(),
      locale: const Locale('en', 'US'),
    );
    await tester.tap(find.text(exportL10n.exportAction));
    await tester.pumpAndSettle();
    expect(repository.exports.single.paper, ExportPaper.letter);
  });

  testWidgets('progress is shown and stopping shares nothing', (tester) async {
    final repository = MemoryExportRepository(pageCount: 4)
      ..gate = Completer<void>();
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tester.tap(find.text(exportL10n.exportAction));
    await tester.pump();
    await tester.pump();
    repository.report(1);
    await tester.pump();
    expect(find.text(exportL10n.exportPagesDone(1, 4)), findsOneWidget);
    await tester.tap(find.text(exportL10n.exportCancel));
    await tester.pumpAndSettle();
    expect(target.shared, isEmpty);
    expect(target.released, hasLength(1));
    expect(find.text(exportL10n.exportAction), findsOneWidget);
  });

  testWidgets('a failed export explains itself and shares nothing', (
    tester,
  ) async {
    final repository = MemoryExportRepository(
      failure: const ExportNotWritten(),
    );
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tester.tap(find.text(exportL10n.exportAction));
    await tester.pumpAndSettle();
    expect(find.text(exportL10n.exportFailureNotWritten), findsOneWidget);
    expect(target.shared, isEmpty);
    expect(target.released, hasLength(1));
  });

  testWidgets('the sheet fits in dark, right-to-left, doubled text', (
    tester,
  ) async {
    await openExportSheet(
      tester,
      MemoryExportRepository(),
      ExportTargetSpy(),
      stressed: true,
    );
    expect(find.text(exportL10n.exportAction), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
