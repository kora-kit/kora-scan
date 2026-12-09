import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/library/domain/library_entries.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/sort_sheet.dart';
import 'package:brick_scan/features/trash/presentation/trash_controller.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _More { select, deleted, settings }

class LibraryTopActions extends ConsumerWidget {
  const new({required this.scope, super.key});

  final LibraryScope scope;

  Future<void> _more(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final deleted = switch (ref.read(trashControllerProvider)) {
      AsyncData(value: Ok(:final value)) => value.length,
      _ => 0,
    };
    final choice = await BrickActionSheet.show<_More>(
      context: context,
      title: l10n.libraryMoreOptions,
      cancelLabel: l10n.libraryCancel,
      actions: [
        BrickSheetAction(
          value: _More.select,
          label: l10n.librarySelectDocuments,
          icon: Icons.checklist_rounded,
        ),
        BrickSheetAction(
          value: _More.deleted,
          label: l10n.libraryRecentlyDeletedCount(deleted),
          icon: Icons.delete_outline_rounded,
        ),
        BrickSheetAction(
          value: _More.settings,
          label: l10n.librarySettings,
          icon: Icons.settings_outlined,
        ),
      ],
    );
    if (!context.mounted) return;
    switch (choice) {
      case null:
        return;
      case _More.select:
        ref.read(librarySelectionProvider.notifier).start();
      case _More.deleted:
        await context.push(AppRoutes.recentlyDeleted);
      case _More.settings:
        await context.push(AppRoutes.settings);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(libraryViewControllerProvider).value;
    ref.watch(trashControllerProvider);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrickIconButton(
          icon: view?.layout == LibraryLayout.grid
              ? Icons.grid_view_rounded
              : Icons.sort_rounded,
          label: l10n.librarySortButton(
            l10n.libraryOrderName(view?.order ?? LibraryOrder.changed),
          ),
          onPressed: () => showSortSheet(context),
        ),
        BrickIconButton(
          icon: Icons.checklist_rounded,
          label: l10n.librarySelectDocuments,
          onPressed: ref.read(librarySelectionProvider.notifier).start,
        ),
        BrickIconButton(
          icon: Icons.more_horiz_rounded,
          label: l10n.libraryMoreOptions,
          onPressed: () => _more(context, ref),
        ),
      ],
    );
  }
}

class SelectionTopActions extends ConsumerWidget {
  const new({required this.scope, required this.selection, super.key});

  final LibraryScope scope;
  final Set<String> selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final visible = switch (ref.watch(libraryEntriesProvider(scope))) {
      AsyncData(value: Ok(:final value)) => [
        for (final entry in value)
          if (entry is DocumentEntry) entry.document.id,
      ],
      _ => const <String>[],
    };
    final all = visible.isNotEmpty && visible.every(selection.contains);
    final chooser = ref.read(librarySelectionProvider.notifier);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrickButton(
          label: all ? l10n.librarySelectNone : l10n.librarySelectAll,
          variant: BrickButtonVariant.quiet,
          size: BrickButtonSize.small,
          onPressed: () => chooser.choose(all ? const [] : visible),
        ),
        BrickIconButton(
          icon: Icons.close_rounded,
          label: l10n.libraryCancelSelection,
          onPressed: chooser.end,
        ),
      ],
    );
  }
}

class HomeDock extends StatelessWidget {
  const new({
    required this.folder,
    required this.onScan,
    required this.onImport,
    super.key,
  });

  final ScanFolder? folder;
  final VoidCallback onScan;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final folder = this.folder;
    return BrickTabBar(
      selectedIndex: 0,
      items: [
        BrickTabItem(
          icon: Icons.folder_copy_outlined,
          selectedIcon: Icons.folder_copy_rounded,
          label: l10n.libraryTitle,
        ),
        BrickTabItem(icon: Icons.file_open_outlined, label: l10n.libraryImport),
        BrickTabItem(
          icon: Icons.delete_outline_rounded,
          label: l10n.libraryDockDeleted,
        ),
        BrickTabItem(
          icon: Icons.settings_outlined,
          label: l10n.librarySettings,
        ),
      ],
      onSelected: (index) => switch (index) {
        1 => onImport(),
        2 => context.push(AppRoutes.recentlyDeleted),
        3 => context.push(AppRoutes.settings),
        _ => null,
      },
      centerAction: BrickTabAction(
        icon: Icons.add_rounded,
        label: folder == null
            ? l10n.libraryScan
            : l10n.libraryScanInto(folder.name),
        onPressed: onScan,
      ),
    );
  }
}

class LibrarySearch extends StatelessWidget {
  const new({required this.folder, required this.folderId, super.key});

  final ScanFolder? folder;
  final String? folderId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final folder = this.folder;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.brick.spacing.md),
      child: BrickSearchBar(
        hint: folder == null
            ? l10n.librarySearchHint
            : l10n.librarySearchIn(folder.name),
        onTap: () => context.push(AppRoutes.searchLocation(folderId)),
      ),
    );
  }
}
