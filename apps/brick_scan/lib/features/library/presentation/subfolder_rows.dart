import 'dart:async';

import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/presentation/folder_actions.dart';
import 'package:brick_scan/features/library/presentation/folder_name_sheet.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SubfolderRows extends ConsumerWidget {
  const new({required this.folder, super.key});

  final ScanFolder folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tree = ref.watch(folderTreeProvider);
    final counts = ref.watch(folderCountsProvider);
    final canHold = tree.canHoldSubfolder(folder);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.brick.spacing.md),
      child: BrickListSection(
        children: [
          for (final child in tree.children(folder.id))
            _SubfolderRow(folder: child, count: counts[child.id] ?? 0),
          BrickListItem(
            title: l10n.libraryNewFolderInside(folder.name),
            subtitle: canHold
                ? null
                : l10n.libraryCannotHoldFolder(maxFolderDepth),
            icon: Icons.create_new_folder_outlined,
            hue: BrickHue.accent,
            muted: !canHold,
            showChevron: false,
            onTap: canHold
                ? () => FolderNameSheet.showCreate(context, parent: folder)
                : null,
          ),
        ],
      ),
    );
  }
}

class _SubfolderRow extends ConsumerWidget {
  const new({required this.folder, required this.count});

  final ScanFolder folder;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void open() => ref.read(libraryScopeChoiceProvider.notifier).scope =
        LibraryScope.folder(folder.id);
    void actions() => unawaited(showFolderActions(context, ref, folder));
    return Semantics(
      label: l10n.librarySubfolderLabel(folder.name, count),
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.libraryFolderOptions): actions,
      },
      child: GestureDetector(
        onLongPress: actions,
        child: BrickListItem(
          title: folder.name,
          subtitle: l10n.libraryDocumentCount(count),
          icon: Icons.folder_outlined,
          onTap: open,
          trailing: BrickIconButton(
            icon: Icons.more_horiz_rounded,
            label: l10n.libraryFolderOptions,
            onPressed: actions,
          ),
        ),
      ),
    );
  }
}
