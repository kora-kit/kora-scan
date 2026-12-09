import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/library_notice.dart';
import 'package:brick_scan/features/vault/domain/folder_documents.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/features/vault/presentation/vault_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> confirmDeleteFolder(
  BuildContext context,
  WidgetRef ref,
  ScanFolder folder,
) async {
  final l10n = AppLocalizations.of(context);
  final count = ref.read(folderCountsProvider)[folder.id] ?? 0;
  final choice = await BrickAlert.show<FolderDocuments?>(
    context,
    title: l10n.libraryDeleteFolderTitle(folder.name),
    message: count == 0
        ? l10n.libraryDeleteFolderEmpty
        : l10n.libraryDeleteFolderHolds(count, folder.name),
    dismissible: true,
    actions: [
      BrickAlertAction(value: null, label: l10n.libraryCancel, isDefault: true),
      if (count == 0)
        BrickAlertAction(
          value: FolderDocuments.moveOut,
          label: l10n.libraryDeleteFolder,
          destructive: true,
        )
      else ...[
        BrickAlertAction(
          value: FolderDocuments.moveOut,
          label: l10n.libraryDeleteFolderMoveOut,
        ),
        BrickAlertAction(
          value: FolderDocuments.delete,
          label: l10n.libraryDeleteFolderWithDocuments,
          destructive: true,
        ),
      ],
    ],
  );
  if (choice == null || !context.mounted) return;
  final failure = await ref
      .read(vaultControllerProvider.notifier)
      .deleteFolder(folder.id, choice);
  if (!context.mounted) return;
  if (failure != null) {
    BrickToast.show(
      context,
      message: l10n.vaultFailure(failure),
      tone: BrickTone.danger,
      icon: Icons.error_outline,
      live: true,
    );
    return;
  }
  final scope = ref.read(libraryScopeChoiceProvider.notifier);
  if (scope.scope.folderId == folder.id) {
    scope.scope = const LibraryScope.every();
  }
  ref.read(libraryNoticeBoardProvider.notifier).notice = NoticeFolderDeleted(
    folder.name,
  );
}
