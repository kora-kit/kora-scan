import 'dart:async';

import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/data/preferences_export_store.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/print/data/memory_print_repository.dart';
import 'package:brick_scan/features/print/data/print_providers.dart';
import 'package:brick_scan/features/print/domain/page_printer.dart';
import 'package:brick_scan/features/print/domain/print_failure.dart';
import 'package:brick_scan/features/print/presentation/print_sheet.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

final _lease = ScanDocument(
  id: 'd1',
  folderId: null,
  title: 'Lease',
  pageCount: 3,
  changedAt: DateTime.utc(2026),
);

Future<void> _open(
  WidgetTester tester,
  MemoryPrintRepository repository,
  MemoryPagePrinter printer, {
  Locale locale = const Locale('en', 'GB'),
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        printRepositoryProvider.overrideWithValue(repository),
        pagePrinterProvider.overrideWithValue(printer),
        exportPreferencesProvider.overrideWithValue(MemoryExportStore()),
        textRepositoryProvider.overrideWithValue(MemoryTextRepository()),
      ],
      child: MaterialApp(
        locale: locale,
        theme: BrickTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en', 'GB'), Locale('en', 'US')],
        home: Builder(
          builder: (context) => BrickScaffold(
            body: BrickButton(
              label: 'open',
              onPressed: () => PrintSheet.show(context, _lease),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }
}

void main() {
  testWidgets('the prepared pages go to the printer and no copy is kept', (
    tester,
  ) async {
    final repository = MemoryPrintRepository();
    final printer = MemoryPagePrinter();
    await _open(tester, repository, printer, locale: const Locale('en', 'US'));
    expect(repository.prepared.single, (
      documentId: 'd1',
      paper: ExportPaper.letter,
    ));
    expect(printer.printed.single.name, 'Lease');
    expect(repository.waiting, isEmpty);
    expect(find.text(_l10n.printTitle), findsNothing);
  });

  testWidgets('closing the system print dialog is not shown as a failure', (
    tester,
  ) async {
    final repository = MemoryPrintRepository();
    final printer = MemoryPagePrinter(answer: PrintHandOff.dismissed);
    await _open(tester, repository, printer);
    expect(printer.printed, hasLength(1));
    expect(repository.waiting, isEmpty);
    expect(find.text(_l10n.printTitle), findsNothing);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });

  testWidgets('a failure to prepare is explained and nothing is printed', (
    tester,
  ) async {
    final repository = MemoryPrintRepository(
      failure: const PrintPageUnreadable(),
    );
    final printer = MemoryPagePrinter();
    await _open(tester, repository, printer);
    expect(find.text(_l10n.printPageUnreadable), findsOneWidget);
    expect(printer.printed, isEmpty);
    await tester.tap(find.text(_l10n.printClose));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.printTitle), findsNothing);
  });

  testWidgets('a device that cannot print says so', (tester) async {
    final repository = MemoryPrintRepository();
    final printer = MemoryPagePrinter(answer: PrintHandOff.unavailable);
    await _open(tester, repository, printer);
    expect(find.text(_l10n.printUnavailable), findsOneWidget);
    expect(repository.waiting, isEmpty);
    await tester.tap(find.text(_l10n.exportSaveAsPdf));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.printUnavailable), findsNothing);
    expect(find.text(_l10n.exportSave), findsOneWidget);
  });

  testWidgets('a job handed to the printer is confirmed', (tester) async {
    await _open(
      tester,
      MemoryPrintRepository(),
      MemoryPagePrinter(),
      settle: false,
    );
    expect(find.text(_l10n.exportPrintSent), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('stopping while preparing prints nothing', (tester) async {
    final repository = MemoryPrintRepository(gate: Completer<void>());
    final printer = MemoryPagePrinter();
    await _open(tester, repository, printer, settle: false);
    await tester.tap(find.text(_l10n.exportCancelPrinting));
    await tester.pump();
    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(printer.printed, isEmpty);
    expect(find.text(_l10n.printTitle), findsNothing);
  });
}
