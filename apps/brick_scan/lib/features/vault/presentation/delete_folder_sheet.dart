import 'package:brick_scan/features/vault/domain/folder_documents.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/features/vault/presentation/vault_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DeleteFolderSheet extends ConsumerStatefulWidget {
  const new({required this.folder, super.key});

  final ScanFolder folder;

  static Future<void> show(BuildContext context, ScanFolder folder) {
    return BrickBottomSheet.show<void>(
      context: context,
      title: AppLocalizations.of(context).vaultDeleteFolderTitle,
      builder: (_) => DeleteFolderSheet(folder: folder),
    );
  }

  @override
  ConsumerState<DeleteFolderSheet> createState() => _DeleteFolderSheetState();
}

class _DeleteFolderSheetState extends ConsumerState<DeleteFolderSheet> {
  VaultFailure? _failure;
  bool _deleting = false;

  Future<void> _delete() async {
    setState(() => _deleting = true);
    final failure = await ref
        .read(vaultControllerProvider.notifier)
        .deleteFolder(widget.folder.id, FolderDocuments.moveOut);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _failure = failure;
      _deleting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.vaultDeleteFolderMessage(widget.folder.name),
          style: tokens.typography.body.copyWith(
            color: tokens.colors.onSurface,
          ),
        ),
        if (failure != null) ...[
          SizedBox(height: tokens.spacing.md),
          BrickStatusBanner(
            message: l10n.vaultFailure(failure),
            tone: BrickTone.danger,
            icon: Icons.error_outline,
          ),
        ],
        SizedBox(height: tokens.spacing.md),
        BrickButton(
          label: l10n.vaultDeleteFolderConfirm,
          variant: BrickButtonVariant.danger,
          icon: Icons.delete_outline,
          loading: _deleting,
          expand: true,
          onPressed: failure == null ? _delete : null,
        ),
        SizedBox(height: tokens.spacing.sm),
        BrickButton(
          label: l10n.vaultKeepFolder,
          variant: BrickButtonVariant.secondary,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
