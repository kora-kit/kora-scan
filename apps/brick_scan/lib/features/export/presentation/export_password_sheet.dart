import 'package:brick_scan/features/export/domain/export_password.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class ExportPasswordSheet extends StatefulWidget {
  const new({super.key});

  static Future<String?> show(BuildContext context) =>
      BrickBottomSheet.show<String>(
        context: context,
        title: AppLocalizations.of(context).exportPasswordProtect,
        builder: (_) => const ExportPasswordSheet(),
      );

  @override
  State<ExportPasswordSheet> createState() => _ExportPasswordSheetState();
}

class _ExportPasswordSheetState extends State<ExportPasswordSheet> {
  String _password = '';
  String _repeat = '';
  bool _shown = false;

  PasswordProblem? get _problem => passwordProblem(_password, _repeat);

  void _done() {
    if (_problem == null) Navigator.of(context).pop(_password);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final problem = _problem;
    final mismatchShown =
        problem == PasswordProblem.mismatch &&
        _repeat.length >= _password.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(
          message: l10n.exportPasswordWarning,
          tone: BrickTone.warning,
          icon: Icons.warning_amber_rounded,
        ),
        SizedBox(height: spacing.md),
        BrickInput(
          label: l10n.exportPassword,
          obscureText: !_shown,
          textInputAction: TextInputAction.next,
          errorText: problem == PasswordProblem.tooLong
              ? l10n.exportPasswordTooLong
              : null,
          onChanged: (text) => setState(() => _password = text),
        ),
        SizedBox(height: spacing.sm),
        BrickInput(
          label: l10n.exportPasswordRepeat,
          obscureText: !_shown,
          textInputAction: TextInputAction.done,
          errorText: mismatchShown ? l10n.exportPasswordMismatch : null,
          onChanged: (text) => setState(() => _repeat = text),
          onSubmitted: (_) => _done(),
        ),
        SizedBox(height: spacing.sm),
        BrickSwitchItem(
          title: l10n.exportPasswordShow,
          icon: Icons.visibility_outlined,
          value: _shown,
          onChanged: (on) => setState(() => _shown = on),
        ),
        SizedBox(height: spacing.lg),
        BrickButton(
          label: l10n.exportPasswordUse,
          icon: Icons.lock_rounded,
          expand: true,
          onPressed: problem == null ? _done : null,
        ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.exportPasswordCancel,
          variant: BrickButtonVariant.quiet,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
