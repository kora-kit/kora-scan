import 'package:brick_scan/features/export/domain/export_password.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class PasswordChoice extends StatelessWidget {
  const new({
    required this.on,
    required this.problem,
    required this.touched,
    required this.onToggle,
    required this.onPassword,
    required this.onRepeat,
    super.key,
  });

  final bool on;
  final PasswordProblem? problem;
  final bool touched;
  final VoidCallback onToggle;
  final ValueChanged<String> onPassword;
  final ValueChanged<String> onRepeat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickSwitchItem(
          title: l10n.exportPasswordProtect,
          subtitle: on ? l10n.exportPasswordOn : l10n.exportPasswordOff,
          icon: Icons.lock_outline,
          value: on,
          onChanged: (_) => onToggle(),
        ),
        if (on) ...[
          BrickStatusBanner(
            message: l10n.exportPasswordWarning,
            tone: BrickTone.warning,
            icon: Icons.warning_amber_outlined,
          ),
          SizedBox(height: spacing.sm),
          BrickInput(
            label: l10n.exportPassword,
            obscureText: true,
            onChanged: onPassword,
            errorText: problem == PasswordProblem.tooLong
                ? l10n.exportPasswordTooLong
                : null,
          ),
          SizedBox(height: spacing.sm),
          BrickInput(
            label: l10n.exportPasswordRepeat,
            obscureText: true,
            onChanged: onRepeat,
            errorText: touched && problem == PasswordProblem.mismatch
                ? l10n.exportPasswordMismatch
                : null,
          ),
        ],
      ],
    );
  }
}
