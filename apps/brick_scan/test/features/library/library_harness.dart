import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/data/memory_capture_repository.dart';
import 'package:brick_scan/features/document_view/data/document_view_providers.dart';
import 'package:brick_scan/features/document_view/data/preferences_view_preferences.dart';
import 'package:brick_scan/features/document_view/domain/page_columns.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/data/preferences_export_store.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/library/data/library_providers.dart';
import 'package:brick_scan/features/library/data/memory_library_preferences.dart';
import 'package:brick_scan/features/library/data/memory_library_repository.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/presentation/library_screen.dart';
import 'package:brick_scan/features/photo_save/data/memory_photo_saver.dart';
import 'package:brick_scan/features/photo_save/data/photo_save_providers.dart';
import 'package:brick_scan/features/print/data/memory_print_repository.dart';
import 'package:brick_scan/features/print/data/print_providers.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/trash/data/memory_trash_repository.dart';
import 'package:brick_scan/features/trash/data/trash_providers.dart';
import 'package:brick_scan/features/trash/presentation/trash_screen.dart';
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

final l10n = AppLocalizationsEn();

const taxesId = 'f-taxes';
const homeId = 'f-home';

ScanFolder folder(String id, String name) =>
    ScanFolder(id: id, name: name, createdAt: DateTime.utc(2026));

class MemoryExportTarget implements ExportTarget {
  final released = <String>[];
  int _folders = 0;

  @override
  Future<String> reserveFolder() async => '/out${++_folders}';

  @override
  Future<ShareOutcome> share(
    List<String> paths, {
    required String mimeType,
  }) async => ShareOutcome.sent;

  @override
  Future<SaveOutcome> save(
    List<String> paths, {
    required String mimeType,
  }) async => const SavedFiles(1);

  @override
  Future<Uint8List> read(String path) async => Uint8List(1);

  @override
  Future<void> release(String folder) async => released.add(folder);
}

class LibraryWorld {
  new({List<ScanFolder> folders = const [], this.welcomed = true})
    : vault = MemoryVaultRepository(folders: folders),
      documents = MemoryDocumentRepository(),
      trash = MemoryTrashRepository(folders: {for (final f in folders) f.id}) {
    library = MemoryLibraryRepository(
      documents: documents,
      trash: trash,
      folders: {for (final f in folders) f.id},
    );
    preferences = MemoryLibraryPreferences(welcome: welcomed);
  }

  final bool welcomed;
  final MemoryVaultRepository vault;
  final MemoryDocumentRepository documents;
  final MemoryTrashRepository trash;
  late final MemoryLibraryRepository library;
  late final MemoryLibraryPreferences preferences;
  final captures = MemoryCaptureRepository();
  final prints = MemoryPrintRepository();
  final printer = MemoryPagePrinter();
  final photos = MemoryPhotoSaver(granted: true);
  final exports = MemoryExportRepository(pageCount: 2);
  final exportTarget = MemoryExportTarget();

  Future<ScanDocument> add(
    String title, {
    String? folderId,
    int pages = 1,
  }) async {
    final made = await documents.createFromImages(
      folderId: folderId,
      title: title,
      imagePaths: [for (var i = 0; i < pages; i++) '/$title-$i.jpg'],
    );
    return (made as Ok<ScanDocument, Object>).value;
  }

  String? folderOf(String id) => documents.documentById(id)?.folderId;
}

Widget _marker(String text) => BrickScaffold(body: Text(text));

Future<void> pumpLibrary(
  WidgetTester tester,
  LibraryWorld world, {
  bool stressed = false,
}) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.vault,
        builder: (context, state) => const LibraryScreen(),
      ),
      GoRoute(
        path: AppRoutes.recentlyDeleted,
        builder: (context, state) => const TrashScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => _marker('settings-screen'),
      ),
      GoRoute(
        path: AppRoutes.tools,
        builder: (context, state) => _marker('tools-screen'),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => _marker('privacy-screen'),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => _marker(
          'search-${state.uri.queryParameters[AppRoutes.folderIdParameter]}',
        ),
      ),
      GoRoute(
        path: AppRoutes.capture,
        builder: (context, state) => _marker(
          'capture-${state.uri.queryParameters[AppRoutes.folderIdParameter]}',
        ),
      ),
      GoRoute(
        path: AppRoutes.document,
        builder: (context, state) => _marker(
          'document-${state.pathParameters[AppRoutes.documentIdParameter]}',
        ),
      ),
      GoRoute(
        path: AppRoutes.merge,
        builder: (context, state) => _marker(
          'merge-${state.uri.queryParameters[AppRoutes.idsParameter]}',
        ),
      ),
      GoRoute(
        path: AppRoutes.sign,
        builder: (context, state) => _marker(
          'sign-${state.pathParameters[AppRoutes.documentIdParameter]}',
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        vaultRepositoryProvider.overrideWithValue(world.vault),
        documentRepositoryProvider.overrideWithValue(world.documents),
        trashRepositoryProvider.overrideWithValue(world.trash),
        libraryRepositoryProvider.overrideWithValue(world.library),
        libraryPreferencesProvider.overrideWithValue(world.preferences),
        captureRepositoryProvider.overrideWithValue(world.captures),
        textRepositoryProvider.overrideWithValue(MemoryTextRepository()),
        printRepositoryProvider.overrideWithValue(world.prints),
        pagePrinterProvider.overrideWithValue(world.printer),
        photoSaverProvider.overrideWithValue(world.photos),
        exportRepositoryProvider.overrideWithValue(world.exports),
        exportTargetProvider.overrideWithValue(world.exportTarget),
        exportPreferencesProvider.overrideWithValue(MemoryExportStore()),
        viewPreferencesProvider.overrideWithValue(
          MemoryViewPreferences(columns: maxPageColumns),
        ),
      ],
      child: MaterialApp.router(
        theme: stressed ? BrickTheme.dark() : BrickTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: stressed
            ? (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child ?? const SizedBox(),
                ),
              )
            : null,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder pill(String name) => find.descendant(
  of: find.byType(BrickPillBar<LibraryScope>),
  matching: find.text(name),
);

Finder card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(BrickCard));
