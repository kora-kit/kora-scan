import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/presentation/drag_host.dart';
import 'package:brick_scan/features/library/presentation/drop_bar.dart';
import 'package:brick_scan/features/library/presentation/library_banners.dart';
import 'package:brick_scan/features/library/presentation/library_body.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/library_drag.dart';
import 'package:brick_scan/features/library/presentation/library_home_parts.dart';
import 'package:brick_scan/features/library/presentation/library_import.dart';
import 'package:brick_scan/features/library/presentation/library_pills.dart';
import 'package:brick_scan/features/library/presentation/selection_bar.dart';
import 'package:brick_scan/features/library/presentation/storage_problem_view.dart';
import 'package:brick_scan/features/library/presentation/subfolder_rows.dart';
import 'package:brick_scan/features/library/presentation/welcome_view.dart';
import 'package:brick_scan/features/vault/domain/folder_tree.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LibraryScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(libraryWelcomeProvider) case AsyncData(value: false)) {
      return WelcomeView(onPrivacy: () => context.push(AppRoutes.privacy));
    }
    return switch (ref.watch(vaultControllerProvider)) {
      AsyncData(value: Err(:final failure)) => StorageProblemView(
        failure: failure,
      ),
      AsyncData(value: Ok(:final value)) => _Library(folders: value),
      _ => const _Library(folders: null),
    };
  }
}

class _Library extends ConsumerWidget {
  const new({required this.folders});

  final List<ScanFolder>? folders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final folders = this.folders ?? const <ScanFolder>[];
    final chosen = ref.watch(libraryScopeChoiceProvider);
    final tree = FolderTree(folders);
    final folder = tree.byId(chosen.folderId);
    final top = folder == null ? null : tree.path(folder).first;
    final scope = chosen is InFolder && folder == null
        ? const LibraryScope.every()
        : chosen;
    final selection = ref.watch(librarySelectionProvider);
    final dragging = ref.watch(
      libraryDragProvider.select((drag) => drag != null),
    );
    final folderId = scope.folderId;
    void scan() => context.push(AppRoutes.captureLocation(folderId));
    void import() => showLibraryImport(context, ref, folderId);
    final names = <String?, String>{
      null: l10n.libraryNoFolder,
      for (final folder in folders) folder.id: folder.name,
    };
    return PopScope(
      canPop: selection == null && scope is EveryDocument,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        if (selection != null) {
          ref.read(librarySelectionProvider.notifier).end();
        } else {
          ref
              .read(libraryScopeChoiceProvider.notifier)
              .scope = switch (folder?.parentId) {
            final parent? => LibraryScope.folder(parent),
            null => const LibraryScope.every(),
          };
        }
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
              context.push(AppRoutes.searchLocation(folderId)),
          const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
              context.push(AppRoutes.searchLocation(folderId)),
          const SingleActivator(LogicalKeyboardKey.keyN, control: true): scan,
          const SingleActivator(LogicalKeyboardKey.keyN, meta: true): scan,
        },
        child: Focus(
          autofocus: true,
          child: LibraryDragHost(
            child: BrickScaffold(
              title: selection == null
                  ? l10n.libraryTitle
                  : l10n.librarySelectedCount(selection.length),
              largeTitle: selection == null,
              padded: false,
              actions: [
                if (selection == null)
                  LibraryTopActions(scope: scope)
                else
                  SelectionTopActions(scope: scope, selection: selection),
              ],
              banner: const LibraryBanners(),
              primaryAction: selection == null
                  ? null
                  : dragging
                  ? const LibraryDropBar()
                  : SelectionBar(
                      selection: selection,
                      scope: scope,
                      folderNames: names,
                    ),
              bottomNavigation: selection == null
                  ? HomeDock(folder: folder, onScan: scan, onImport: import)
                  : null,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (selection == null)
                    LibrarySearch(folder: folder, folderId: folderId),
                  SizedBox(height: context.brick.spacing.sm),
                  LibraryPills(
                    folders: tree.children(null),
                    scope: top == null ? scope : LibraryScope.folder(top.id),
                  ),
                  if (folder != null) FolderHeader(folder: folder),
                  SizedBox(height: context.brick.spacing.xs),
                  Expanded(
                    child: LibraryBody(
                      scope: scope,
                      leading: folder == null
                          ? null
                          : SubfolderRows(folder: folder),
                      folderNames: names,
                      onScan: scan,
                      onImport: import,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
