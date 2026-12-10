import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/text/data/memory_text_repository.dart';
import 'package:kora_scan/features/text/data/text_providers.dart';
import 'package:kora_scan/features/text/domain/search_hit.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_scan/l10n/app_localizations_en.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

final textL10n = AppLocalizationsEn();

SearchHit hit(String id, String title, {String? folderId, String? excerpt}) => (
  document: ScanDocument(
    id: id,
    folderId: folderId,
    title: title,
    pageCount: 2,
    changedAt: DateTime.utc(2026),
  ),
  titleMarks: const [],
  pageIds: const [],
  excerpt: excerpt,
  excerptMarks: excerpt == null ? const [] : const [(start: 4, length: 7)],
);

Future<ProviderContainer> pumpText(
  WidgetTester tester,
  MemoryTextRepository repository,
  Widget child, {
  bool stressed = false,
}) async {
  final container = ProviderContainer(
    overrides: [textRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: stressed ? KoraTheme.dark() : KoraTheme.light(),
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
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}
