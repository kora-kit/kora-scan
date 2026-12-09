import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/codes/data/code_providers.dart';
import 'package:brick_scan/features/codes/data/memory_code_actions.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_screen.dart';
import 'package:brick_scan/features/documents/presentation/document_screen.dart';
import 'package:brick_scan/features/documents/presentation/facing_split_screen.dart';
import 'package:brick_scan/features/documents/presentation/folder_screen.dart';
import 'package:brick_scan/features/pdf_import/data/memory_pdf_import_repository.dart';
import 'package:brick_scan/features/pdf_import/data/pdf_import_providers.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final l10n = AppLocalizationsEn();

class FakeImageSource implements PageImageSource {
  final picks = <PickedImages>[];
  int discarded = 0;

  @override
  Future<PickedImages> pickImages() async =>
      picks.isEmpty ? const ImagesNotChosen() : picks.removeAt(0);

  @override
  Future<void> discardPicked() async => discarded++;
}

final importedAt = DateTime.utc(2026, 12, 9, 14, 30);

Future<void> pumpAt(
  WidgetTester tester,
  MemoryDocumentRepository repository,
  String location, {
  FakeImageSource? source,
  MemoryPdfImportRepository? pdfs,
  MemoryPdfFileSource? pdfSource,
  bool stressed = false,
  MemoryCodeActions? codeActions,
  MemoryTextRepository? texts,
}) async {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: AppRoutes.vault,
        builder: (context, state) => const BrickScaffold(body: SizedBox()),
      ),
      GoRoute(
        path: AppRoutes.folder,
        builder: (context, state) => FolderScreen(
          folderId: state.uri.queryParameters[AppRoutes.folderIdParameter],
          title: 'Taxes',
        ),
      ),
      GoRoute(
        path: AppRoutes.document,
        builder: (context, state) => DocumentScreen(
          documentId: state.pathParameters[AppRoutes.documentIdParameter]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.facingSplit,
        builder: (context, state) => FacingSplitScreen(
          documentId: state.pathParameters[AppRoutes.documentIdParameter]!,
          pageId: state.pathParameters[AppRoutes.pageIdParameter]!,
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
        path: AppRoutes.backCorners,
        builder: (context, state) => CornerEditorScreen(
          documentId: state.pathParameters[AppRoutes.documentIdParameter]!,
          pageId: state.pathParameters[AppRoutes.pageIdParameter]!,
          back: true,
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentRepositoryProvider.overrideWithValue(repository),
        textRepositoryProvider.overrideWithValue(
          texts ?? MemoryTextRepository(),
        ),
        codeActionsProvider.overrideWithValue(
          codeActions ?? MemoryCodeActions(),
        ),
        pageImageSourceProvider.overrideWithValue(source ?? FakeImageSource()),
        clockProvider.overrideWithValue(() => importedAt),
        pdfImportRepositoryProvider.overrideWithValue(
          pdfs ?? MemoryPdfImportRepository(),
        ),
        pdfFileSourceProvider.overrideWithValue(
          pdfSource ?? MemoryPdfFileSource(const []),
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
}
