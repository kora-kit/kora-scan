import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final exportL10n = AppLocalizationsEn();

class ExportTargetSpy implements ExportTarget {
  final shared = <(List<String>, String)>[];
  final released = <String>[];

  @override
  Future<String> reserveFolder() async => '/private';

  @override
  Future<void> share(List<String> paths, {required String mimeType}) async =>
      shared.add((paths, mimeType));

  @override
  Future<void> release(String folder) async => released.add(folder);
}

final exportedDocument = ScanDocument(
  id: 'd1',
  folderId: null,
  title: 'Lease: 2026',
  pageCount: 3,
  changedAt: DateTime.utc(2026),
);

Future<void> openExportSheet(
  WidgetTester tester,
  MemoryExportRepository repository,
  ExportTargetSpy target, {
  Locale locale = const Locale('en', 'GB'),
  bool stressed = false,
  MemoryTextRepository? texts,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        exportRepositoryProvider.overrideWithValue(repository),
        exportTargetProvider.overrideWithValue(target),
        textRepositoryProvider.overrideWithValue(
          texts ?? MemoryTextRepository(),
        ),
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
              onPressed: () => ExportSheet.show(context, exportedDocument),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}
