import 'dart:async';

import 'package:brick_scan/features/library/presentation/delete_folder.dart';
import 'package:brick_scan/features/library/presentation/folder_name_sheet.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _FolderAction { rename, select, delete }

Future<void> showFolderActions(
  BuildContext context,
  WidgetRef ref,
  ScanFolder folder, {
  bool offerSelect = false,
}) async {
  final l10n = AppLocalizations.of(context);
  unawaited(BrickHaptics.selection());
  final action = await BrickActionSheet.show<_FolderAction>(
    context: context,
    title: folder.name,
    cancelLabel: l10n.libraryCancel,
    actions: [
      BrickSheetAction(
        value: _FolderAction.rename,
        label: l10n.libraryRenameFolder,
        icon: Icons.drive_file_rename_outline,
      ),
      if (offerSelect)
        BrickSheetAction(
          value: _FolderAction.select,
          label: l10n.librarySelectDocuments,
          icon: Icons.checklist_rounded,
        ),
      BrickSheetAction(
        value: _FolderAction.delete,
        label: l10n.libraryDeleteFolder,
        icon: Icons.folder_delete_outlined,
        destructive: true,
      ),
    ],
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _FolderAction.rename:
      await FolderNameSheet.showRename(context, folder);
    case _FolderAction.select:
      ref.read(librarySelectionProvider.notifier).start();
    case _FolderAction.delete:
      await confirmDeleteFolder(context, ref, folder);
  }
}
