import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/features/vault/presentation/vault_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FolderNameSheet extends ConsumerStatefulWidget {
  const new({this.folder, super.key});

  final ScanFolder? folder;

  static Future<void> showCreate(BuildContext context) {
    return BrickBottomSheet.show<void>(
      context: context,
      title: AppLocalizations.of(context).vaultNewFolder,
      builder: (_) => const FolderNameSheet(),
    );
  }

  static Future<void> showRename(BuildContext context, ScanFolder folder) {
    return BrickBottomSheet.show<void>(
      context: context,
      title: AppLocalizations.of(context).vaultRenameFolder,
      builder: (_) => FolderNameSheet(folder: folder),
    );
  }

  @override
  ConsumerState<FolderNameSheet> createState() => _FolderNameSheetState();
}

class _FolderNameSheetState extends ConsumerState<FolderNameSheet> {
  late final _name = TextEditingController(text: widget.folder?.name);
  VaultFailure? _failure;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final controller = ref.read(vaultControllerProvider.notifier);
    final folder = widget.folder;
    final failure = folder == null
        ? await controller.createFolder(_name.text)
        : await controller.renameFolder(folder.id, _name.text);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _failure = failure;
      _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickInput(
          label: l10n.vaultFolderNameLabel,
          controller: _name,
          errorText: failure == null ? null : l10n.vaultFailure(failure),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: context.brick.spacing.md),
        BrickButton(
          label: widget.folder == null ? l10n.vaultCreate : l10n.vaultSave,
          loading: _saving,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
