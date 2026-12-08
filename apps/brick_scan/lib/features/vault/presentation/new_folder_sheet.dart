import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/features/vault/presentation/vault_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class NewFolderSheet extends ConsumerStatefulWidget {
  const new({super.key});

  static Future<void> show(BuildContext context) {
    return BrickBottomSheet.show<void>(
      context: context,
      title: AppLocalizations.of(context).vaultNewFolder,
      builder: (_) => const NewFolderSheet(),
    );
  }

  @override
  ConsumerState<NewFolderSheet> createState() => _NewFolderSheetState();
}

class _NewFolderSheetState extends ConsumerState<NewFolderSheet> {
  final _name = TextEditingController();
  VaultFailure? _failure;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final failure = await ref
        .read(vaultControllerProvider.notifier)
        .createFolder(_name.text);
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
          label: l10n.vaultCreate,
          loading: _saving,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
