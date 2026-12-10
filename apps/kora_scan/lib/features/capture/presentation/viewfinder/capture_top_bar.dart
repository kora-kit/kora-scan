import 'package:kora_scan/features/capture/domain/capture_settings.dart';
import 'package:kora_scan/features/capture/presentation/capture_state.dart';
import 'package:kora_scan/features/capture/presentation/capture_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class CaptureTopBar extends StatelessWidget {
  const new({
    required this.capture,
    required this.light,
    required this.dark,
    required this.onClose,
    required this.onLight,
    required this.onSettings,
    super.key,
  });

  final CaptureState capture;
  final LightMode light;
  final bool dark;
  final VoidCallback onClose;
  final VoidCallback onLight;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.sm),
      child: Row(
        children: [
          KoraIconButton(
            icon: Icons.close_rounded,
            label: l10n.captureClose,
            onPressed: onClose,
          ),
          const Spacer(),
          if (capture.torch != TorchStatus.missing)
            _LightButton(
              light: light,
              lit: capture.lit,
              refused: capture.torch == TorchStatus.refused,
              calling: dark && !capture.lit,
              onPressed: onLight,
            ),
          SizedBox(width: spacing.xs),
          KoraIconButton(
            icon: Icons.tune_rounded,
            label: l10n.captureSettingsOpen,
            onPressed: onSettings,
          ),
        ],
      ),
    );
  }
}

class _LightButton extends StatelessWidget {
  const new({
    required this.light,
    required this.lit,
    required this.refused,
    required this.calling,
    required this.onPressed,
  });

  final LightMode light;
  final bool lit;
  final bool refused;
  final bool calling;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    return Semantics(
      button: true,
      toggled: lit,
      label: l10n.captureLightLabel,
      value: refused ? l10n.captureLightRefused : l10n.captureLight(light),
      excludeSemantics: true,
      child: AnimatedScale(
        scale: calling ? 1 / tokens.motion.pressScale : 1,
        duration: tokens.motion.slow,
        curve: tokens.motion.bounce,
        child: KoraRoundButton(
          icon: switch (light) {
            LightMode.auto => Icons.flash_auto_rounded,
            LightMode.on => Icons.flash_on_rounded,
            LightMode.off => Icons.flash_off_rounded,
          },
          label: l10n.captureLight(light),
          showLabel: false,
          tone: lit ? KoraRoundTone.accent : KoraRoundTone.neutral,
          haptic: KoraHapticKind.selection,
          onPressed: refused ? null : onPressed,
        ),
      ),
    );
  }
}
