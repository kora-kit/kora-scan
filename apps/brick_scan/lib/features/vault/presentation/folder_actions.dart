import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/presentation/delete_folder_sheet.dart';
import 'package:brick_scan/features/vault/presentation/folder_name_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _FolderAction { open, rename, delete }

Future<void> showFolderActions(BuildContext context, ScanFolder folder) async {
  final l10n = AppLocalizations.of(context);
  final action = await BrickActionSheet.show<_FolderAction>(
    context: context,
    title: folder.name,
    actions: [
      BrickSheetAction(
        value: _FolderAction.open,
        label: l10n.vaultOpen,
        icon: Icons.folder_open_outlined,
      ),
      BrickSheetAction(
        value: _FolderAction.rename,
        label: l10n.vaultRename,
        icon: Icons.drive_file_rename_outline,
      ),
      BrickSheetAction(
        value: _FolderAction.delete,
        label: l10n.vaultDelete,
        icon: Icons.delete_outline,
        destructive: true,
      ),
    ],
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _FolderAction.open:
      await context.push(
        AppRoutes.folderLocation(id: folder.id, name: folder.name),
      );
    case _FolderAction.rename:
      await FolderNameSheet.showRename(context, folder);
    case _FolderAction.delete:
      await DeleteFolderSheet.show(context, folder);
  }
}
