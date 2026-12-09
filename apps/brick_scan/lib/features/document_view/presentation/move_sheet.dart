import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/data/document_view_providers.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final class _Destination {
  const new(this.folderId);

  final String? folderId;
}

abstract final class MoveSheet {
  static Future<void> show(BuildContext context, ScanDocument document) async {
    final l10n = AppLocalizations.of(context);
    final container = ProviderScope.containerOf(context);
    final folders = switch (await container
        .read(vaultRepositoryProvider)
        .listFolders()) {
      Ok(:final value) => value,
      Err() => const <ScanFolder>[],
    };
    if (!context.mounted) return;
    final chosen = await BrickActionSheet.show<_Destination>(
      context: context,
      title: l10n.documentMoveTitle,
      actions: [
        BrickSheetAction(
          value: const _Destination(null),
          label: l10n.documentNoFolder,
          icon: document.folderId == null ? Icons.check : Icons.inbox_outlined,
        ),
        for (final folder in folders)
          BrickSheetAction(
            value: _Destination(folder.id),
            label: folder.name,
            icon: folder.id == document.folderId
                ? Icons.check
                : Icons.folder_outlined,
          ),
      ],
    );
    if (chosen == null || chosen.folderId == document.folderId) return;
    final result = await container
        .read(documentViewRepositoryProvider)
        .move(document.id, chosen.folderId);
    container
      ..invalidate(documentControllerProvider(document.id))
      ..invalidate(folderDocumentsControllerProvider);
    if (!context.mounted) return;
    BrickToast.show(
      context,
      message: switch (result) {
        Ok() => l10n.documentMoved,
        Err(:final failure) => l10n.documentFailure(failure),
      },
    );
  }
}
