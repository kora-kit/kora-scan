import 'dart:async';

import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/presentation/drop_pills.dart';
import 'package:brick_scan/features/library/presentation/folder_actions.dart';
import 'package:brick_scan/features/library/presentation/folder_name_sheet.dart';
import 'package:brick_scan/features/library/presentation/folder_path.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/library_drag.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class LibraryPills extends ConsumerWidget {
  const new({required this.folders, required this.scope, super.key});

  final List<ScanFolder> folders;
  final LibraryScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dragging = ref.watch(
      libraryDragProvider.select((drag) => drag != null),
    );
    return KeyedSubtree(
      key: const PageStorageKey('library-pills'),
      child: dragging
          ? DropPills(folders: folders)
          : _Pills(folders: folders, scope: scope),
    );
  }
}

class _Pills extends ConsumerWidget {
  const new({required this.folders, required this.scope});

  final List<ScanFolder> folders;
  final LibraryScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return BrickPillBar<LibraryScope>(
      padding: EdgeInsets.symmetric(horizontal: spacing.md),
      pills: [
        BrickPill(
          value: const LibraryScope.every(),
          label: l10n.libraryAll,
          icon: Icons.layers_outlined,
        ),
        if (folders.isNotEmpty)
          BrickPill(
            value: const LibraryScope.noFolder(),
            label: l10n.libraryNoFolder,
            icon: Icons.inbox_outlined,
          ),
        for (final folder in folders)
          BrickPill(
            value: LibraryScope.folder(folder.id),
            label: folder.name,
            icon: Icons.folder_outlined,
          ),
      ],
      selected: scope,
      onChanged: (value) =>
          ref.read(libraryScopeChoiceProvider.notifier).scope = value,
      onLongPress: (value) {
        for (final folder in folders) {
          if (folder.id == value.folderId) {
            unawaited(showFolderActions(context, ref, folder));
          }
        }
      },
      trailing: BrickIconButton(
        icon: Icons.create_new_folder_outlined,
        label: l10n.libraryNewFolder,
        onPressed: () => FolderNameSheet.showCreate(context),
      ),
    );
  }
}

class FolderHeader extends ConsumerWidget {
  const new({required this.folder, super.key});

  final ScanFolder folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final count = ref.watch(folderCountsProvider)[folder.id] ?? 0;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spacing.md + tokens.spacing.xs,
        tokens.spacing.sm,
        tokens.spacing.sm,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FolderPath(folder: folder),
                  Text(
                    folder.name,
                    style: tokens.typography.title3.copyWith(
                      color: tokens.colors.onSurface,
                    ),
                  ),
                  Text(
                    l10n.libraryDocumentCount(count),
                    style: tokens.typography.footnote.copyWith(
                      color: tokens.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          BrickIconButton(
            icon: Icons.more_horiz_rounded,
            label: l10n.libraryFolderOptions,
            onPressed: () =>
                showFolderActions(context, ref, folder, offerSelect: true),
          ),
        ],
      ),
    );
  }
}
