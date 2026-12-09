import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/combine/data/combine_providers.dart';
import 'package:brick_scan/features/combine/data/memory_combine_repository.dart';
import 'package:brick_scan/features/combine/presentation/merge_screen.dart';
import 'package:brick_scan/features/combine/presentation/split_screen.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/vault/data/memory_vault_repository.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final mergeL10n = AppLocalizationsEn();

final bills = ScanFolder(
  id: 'bills',
  name: 'Bills',
  createdAt: DateTime.utc(2026),
);

Future<ScanDocument> addDocument(
  MemoryDocumentRepository documents,
  String title, {
  int pages = 3,
  String? folderId,
}) async {
  final created = await documents.createFromImages(
    folderId: folderId,
    title: title,
    imagePaths: [for (var i = 1; i <= pages; i++) '/$title-$i.png'],
  );
  return (created as Ok<ScanDocument, Object>).value;
}

Future<void> pumpMerge(
  WidgetTester tester, {
  required MemoryDocumentRepository documents,
  required MemoryCombineRepository combine,
  required List<String> seed,
  bool stressed = false,
}) => pumpTool(
  tester,
  documents: documents,
  combine: combine,
  location: AppRoutes.mergeLocation(seed),
  stressed: stressed,
);

Future<void> pumpTool(
  WidgetTester tester, {
  required MemoryDocumentRepository documents,
  required MemoryCombineRepository combine,
  required String location,
  bool stressed = false,
}) async {
  tester.view
    ..physicalSize = const Size(1200, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(
        path: '/start',
        builder: (context, state) => BrickScaffold(
          body: BrickButton(
            label: 'start',
            onPressed: () => context.push(location),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.merge,
        builder: (context, state) => MergeScreen(
          seed: state.uri.queryParameters[AppRoutes.idsParameter] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.split,
        builder: (context, state) => SplitScreen(
          documentId: state.pathParameters[AppRoutes.documentIdParameter]!,
          picked: state.uri.queryParameters[AppRoutes.pagesParameter] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.document,
        builder: (context, state) => BrickScaffold(
          body: Text(
            'opened ${state.pathParameters[AppRoutes.documentIdParameter]}',
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        combineRepositoryProvider.overrideWithValue(combine),
        documentRepositoryProvider.overrideWithValue(documents),
        vaultRepositoryProvider.overrideWithValue(
          MemoryVaultRepository(folders: [bills]),
        ),
        textRepositoryProvider.overrideWithValue(MemoryTextRepository()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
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
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.tap(find.text('start'));
  await tester.pumpAndSettle();
}
