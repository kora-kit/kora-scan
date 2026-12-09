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
  final tree = ref.read(folderTreeProvider);
  final inner = tree.subtree(folder.id).length - 1;
  final parent = tree.byId(folder.parentId);
  final empty = count == 0 && inner == 0;
  final choice = await BrickAlert.show<FolderDocuments?>(
    context,
    title: l10n.libraryDeleteFolderTitle(folder.name),
    message: switch ((empty, inner)) {
      (true, _) => l10n.libraryDeleteFolderEmpty,
      (false, 0) => l10n.libraryDeleteFolderHolds(count, folder.name),
      _ => l10n.libraryDeleteFolderHoldsAll(
        folder.name,
        l10n.libraryDocumentCount(count),
        l10n.libraryFolderCount(inner),
      ),
    },
    dismissible: true,
    actions: [
      BrickAlertAction(value: null, label: l10n.libraryCancel, isDefault: true),
      if (empty)
        BrickAlertAction(
          value: FolderDocuments.moveOut,
          label: l10n.libraryDeleteFolder,
          destructive: true,
        )
      else ...[
        BrickAlertAction(
          value: FolderDocuments.moveOut,
          label: switch (parent) {
            null => l10n.libraryDeleteFolderMoveOut,
            final parent => l10n.libraryDeleteFolderMoveUp(parent.name),
          },
        ),
        BrickAlertAction(
          value: FolderDocuments.delete,
          label: inner == 0
              ? l10n.libraryDeleteFolderWithDocuments
              : l10n.libraryDeleteFolderWithEverything,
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
  final shown = scope.scope.folderId;
  if (shown != null && tree.isWithin(shown, folder.id)) {
    scope.scope = switch (folder.parentId) {
      final parentId? => LibraryScope.folder(parentId),
      null => const LibraryScope.every(),
    };
  }
  ref.read(libraryNoticeBoardProvider.notifier).notice = NoticeFolderDeleted(
    folder.name,
  );
}
