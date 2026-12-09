import 'dart:async';

import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/data/preferences_export_store.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'export_harness.dart';

void main() {
  testWidgets('a PDF is shared under the title as its name, then removed', (
    tester,
  ) async {
    final repository = MemoryExportRepository(pageCount: 3);
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tapText(tester, exportL10n.exportPageSize);
    await tapText(tester, exportL10n.exportPaperLetter);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.exports.single.paper, ExportPaper.letter);
    expect(target.shared.single.$1, ['/private/Lease 2026.pdf']);
    expect(target.shared.single.$2, pdfMimeType);
    expect(target.released, ['/private']);
    expect(find.text(exportL10n.exportShare), findsNothing);
  });

  testWidgets('a typed file name replaces the title, cleaned', (tester) async {
    final target = ExportTargetSpy();
    await openExportSheet(tester, MemoryExportRepository(), target);
    await typeInto(tester, exportL10n.exportFileName, '  signed/copy ');
    await tapText(tester, exportL10n.exportShare);
    expect(target.shared.single.$1, ['/private/signed copy.pdf']);
  });

  testWidgets('an emptied file name says the title will be used', (
    tester,
  ) async {
    final target = ExportTargetSpy();
    await openExportSheet(tester, MemoryExportRepository(), target);
    await typeInto(tester, exportL10n.exportFileName, ' / ');
    expect(find.text(exportL10n.exportFileNameEmpty), findsOneWidget);
    await tapText(tester, exportL10n.exportShare);
    expect(target.shared.single.$1, ['/private/Lease 2026.pdf']);
  });

  testWidgets('chosen pages are shared as images in the chosen type', (
    tester,
  ) async {
    final repository = MemoryExportRepository(pageCount: 3);
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tapText(tester, exportL10n.exportFormatImages);
    await tapText(tester, exportL10n.exportFormatPng);
    await tapText(tester, exportL10n.exportPages);
    await tester.tap(find.bySemanticsLabel(exportL10n.exportPageCheck(2)));
    await tester.pumpAndSettle();
    expect(find.text(exportL10n.exportPagesSome(2, 3)), findsOneWidget);
    await tapText(tester, exportL10n.exportDone);
    expect(find.text(exportL10n.exportPagesSome(2, 3)), findsOneWidget);
    await tapText(tester, exportL10n.exportShare);
    final images = repository.imageExports.single;
    expect(images.format, ImageFileFormat.png);
    expect(images.pageIds, hasLength(2));
    expect(target.shared.single.$1, hasLength(2));
    expect(target.shared.single.$2, ImageFileFormat.png.mimeType);
  });

  testWidgets('the paper defaults to the region of the device', (tester) async {
    final repository = MemoryExportRepository();
    await openExportSheet(
      tester,
      repository,
      ExportTargetSpy(),
      locale: const Locale('en', 'US'),
    );
    expect(find.text(exportL10n.exportPaperLetter), findsOneWidget);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.exports.single.paper, ExportPaper.letter);
  });

  testWidgets('the last format and page size are chosen again next time', (
    tester,
  ) async {
    final preferences = MemoryExportStore();
    await openExportSheet(
      tester,
      MemoryExportRepository(),
      ExportTargetSpy(),
      preferences: preferences,
    );
    await tapText(tester, exportL10n.exportFormatImages);
    await tapText(tester, exportL10n.exportShare);
    expect(preferences.remembered?.format, ExportFormat.images);
    expect(preferences.remembered?.paper, ExportPaper.a4);
  });

  testWidgets('progress counts pages and stopping shares nothing', (
    tester,
  ) async {
    final repository = MemoryExportRepository(pageCount: 4)
      ..gate = Completer<void>();
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tester.tap(find.text(exportL10n.exportShare));
    await tester.pump();
    await tester.pump();
    repository.report(1);
    await tester.pump();
    expect(find.text(exportL10n.exportStepPages(1, 4)), findsOneWidget);
    await tester.tap(find.text(exportL10n.exportCancelExport));
    await tester.pumpAndSettle();
    expect(target.shared, isEmpty);
    expect(target.released, hasLength(1));
    expect(find.text(exportL10n.exportShare), findsOneWidget);
  });

  testWidgets('a failed export explains itself and shares nothing', (
    tester,
  ) async {
    final target = ExportTargetSpy();
    await openExportSheet(
      tester,
      MemoryExportRepository(failure: const ExportNotWritten()),
      target,
    );
    await tapText(tester, exportL10n.exportShare);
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
    for (final format in [
      exportL10n.exportFormatImages,
      exportL10n.exportKindText,
      exportL10n.exportFormatWord,
      exportL10n.exportKindPdf,
    ]) {
      await tapText(tester, format);
      expect(tester.takeException(), isNull);
    }
  });
}
