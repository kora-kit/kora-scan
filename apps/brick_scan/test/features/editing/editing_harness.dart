import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_screen.dart';
import 'package:brick_scan/features/documents/presentation/facing_split_screen.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_screen.dart';
import 'package:brick_scan/features/editing/presentation/page_grid_screen.dart';
import 'package:brick_scan/features/editing/presentation/review_studio_screen.dart';
import 'package:brick_scan/features/editing/presentation/trim_editor_screen.dart';
import 'package:brick_scan/features/flatten/data/flatten_providers.dart';
import 'package:brick_scan/features/flatten/data/memory_flatten_repository.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/trash/data/memory_trash_repository.dart';
import 'package:brick_scan/features/trash/data/trash_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final l10n = AppLocalizationsEn();

Future<String> scanOf(MemoryDocumentRepository repository, int pages) async {
  final created = await repository.createFromImages(
    folderId: null,
    title: 'Lease',
    imagePaths: [for (var i = 0; i < pages; i++) '/tmp/page$i.jpg'],
  );
  return (created as Ok<ScanDocument, Object>).value.id;
}

Future<DocumentDetail> detailOf(
  MemoryDocumentRepository repository,
  String id,
) async =>
    (await repository.getDocument(id) as Ok<DocumentDetail, Object>).value;

Future<void> pumpEditing(
  WidgetTester tester,
  MemoryDocumentRepository repository,
  String location, {
  MemoryTrashRepository? trash,
  bool stressed = false,
  bool settle = true,
}) async {
  final router = GoRouter(
    initialLocation: AppRoutes.vault,
    routes: [
      GoRoute(
        path: AppRoutes.vault,
        builder: (context, state) => const BrickScaffold(body: SizedBox()),
      ),
      GoRoute(
        path: AppRoutes.document,
        builder: (context, state) => const BrickScaffold(body: SizedBox()),
      ),
      GoRoute(
        path: AppRoutes.review,
        builder: (context, state) => ReviewStudioScreen(
          documentId: state.pathParameters[AppRoutes.documentIdParameter]!,
          pageId: state.uri.queryParameters[AppRoutes.pageIdParameter],
          fresh: state.uri.queryParameters.containsKey(
            AppRoutes.freshParameter,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.pages,
        builder: (context, state) => PageGridScreen(
          documentId: state.pathParameters[AppRoutes.documentIdParameter]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.corners,
        builder: (context, state) => CornerEditorScreen(
          documentId: state.pathParameters[AppRoutes.documentIdParameter]!,
          pageId: state.pathParameters[AppRoutes.pageIdParameter]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.trim,
        builder: (context, state) => TrimEditorScreen(
          documentId: state.pathParameters[AppRoutes.documentIdParameter]!,
          pageId: state.pathParameters[AppRoutes.pageIdParameter]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.look,
        builder: (context, state) => LookEditorScreen(
          documentId: state.pathParameters[AppRoutes.documentIdParameter]!,
          pageId: state.pathParameters[AppRoutes.pageIdParameter]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.facingSplit,
        builder: (context, state) => FacingSplitScreen(
          documentId: state.pathParameters[AppRoutes.documentIdParameter]!,
          pageId: state.pathParameters[AppRoutes.pageIdParameter]!,
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentRepositoryProvider.overrideWithValue(repository),
        textRepositoryProvider.overrideWithValue(MemoryTextRepository()),
        flattenRepositoryProvider.overrideWithValue(MemoryFlattenRepository()),
        trashRepositoryProvider.overrideWithValue(
          trash ?? MemoryTrashRepository(),
        ),
      ],
      child: MaterialApp.router(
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
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  unawaitedPush(tester, location);
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }
}

void unawaitedPush(WidgetTester tester, String location) {
  final context = tester.element(find.byType(BrickScaffold).first);
  GoRouter.of(context).push<void>(location).ignore();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> letToastGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 30));
  await tester.pumpAndSettle();
}
