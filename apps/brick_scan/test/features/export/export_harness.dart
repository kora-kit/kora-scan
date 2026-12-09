import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/data/preferences_export_store.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/print/data/print_providers.dart';
import 'package:brick_scan/features/print/domain/page_printer.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final exportL10n = AppLocalizationsEn();

const exportedTitle = 'Lease: 2026';

final exportedDocument = ScanDocument(
  id: 'd1',
  folderId: null,
  title: exportedTitle,
  pageCount: 3,
  changedAt: DateTime.utc(2026),
);

class ExportTargetSpy implements ExportTarget {
  final shared = <(List<String>, String)>[];
  final saved = <(List<String>, String)>[];
  final released = <String>[];
  SaveOutcome saveAnswer = const SavedFiles(2500000);

  @override
  Future<String> reserveFolder() async => '/private';

  @override
  Future<ShareOutcome> share(
    List<String> paths, {
    required String mimeType,
  }) async {
    shared.add((paths, mimeType));
    return ShareOutcome.sent;
  }

  @override
  Future<SaveOutcome> save(
    List<String> paths, {
    required String mimeType,
  }) async {
    saved.add((paths, mimeType));
    return saveAnswer;
  }

  @override
  Future<Uint8List> read(String path) async => Uint8List(1);

  @override
  Future<void> release(String folder) async => released.add(folder);
}

class PrinterSpy implements PagePrinter {
  new([this.answer = PrintHandOff.sent]);

  final PrintHandOff answer;
  final printed = <String>[];

  @override
  Future<PrintHandOff> print(Uint8List pdf, {required String name}) async {
    printed.add(name);
    return answer;
  }
}

typedef TextStates = List<PageTextState> Function(String documentId);

Future<List<ScanDocument>> openExportSheet(
  WidgetTester tester,
  MemoryExportRepository repository,
  ExportTargetSpy target, {
  Locale locale = const Locale('en', 'GB'),
  bool stressed = false,
  List<PageTextState>? textStates,
  PrinterSpy? printer,
  MemoryExportStore? preferences,
  List<String> titles = const [exportedTitle],
  ExportFormat? format,
}) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final documents = MemoryDocumentRepository();
  final made = <ScanDocument>[];
  for (final title in titles) {
    final created = await documents.createFromImages(
      folderId: null,
      title: title,
      imagePaths: ['/$title-1.png', '/$title-2.png', '/$title-3.png'],
    );
    made.add((created as Ok<ScanDocument, Object>).value);
  }
  final texts = MemoryTextRepository(
    documents: {
      for (final document in made)
        document.id: textStates ?? List.filled(3, PageTextState.done),
    },
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        exportRepositoryProvider.overrideWithValue(repository),
        exportTargetProvider.overrideWithValue(target),
        exportPreferencesProvider.overrideWithValue(
          preferences ?? MemoryExportStore(),
        ),
        documentRepositoryProvider.overrideWithValue(documents),
        textRepositoryProvider.overrideWithValue(texts),
        pagePrinterProvider.overrideWithValue(printer ?? PrinterSpy()),
      ],
      child: MaterialApp(
        locale: locale,
        theme: stressed ? BrickTheme.dark() : BrickTheme.light(),
        builder: stressed
            ? (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
              )
            : null,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en', 'GB'), Locale('en', 'US')],
        home: Builder(
          builder: (context) => BrickScaffold(
            body: BrickButton(
              label: 'open',
              onPressed: () =>
                  ExportSheet.showMany(context, made, format: format),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return made;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> typeInto(WidgetTester tester, String label, String text) async {
  await tester.enterText(
    find.ancestor(of: find.text(label), matching: find.byType(BrickInput)),
    text,
  );
  await tester.pumpAndSettle();
}

Future<void> tapAndWatch(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  for (var frame = 0; frame < 10; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
