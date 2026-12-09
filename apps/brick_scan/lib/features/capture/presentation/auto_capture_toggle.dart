import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AutoCaptureToggle extends ConsumerWidget {
  const new({required this.folderId, required this.on, super.key});

  final String? folderId;
  final bool on;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final colors = tokens.colors;
    final controller = ref.read(captureControllerProvider(folderId).notifier);
    return Semantics(
      toggled: on,
      liveRegion: true,
      button: true,
      label: l10n.autoCapture,
      value: on ? l10n.autoCaptureWaiting : l10n.autoCaptureOff,
      excludeSemantics: true,
      child: BrickPressable(
        onTap: () => controller.setAutoCapture(on: !on),
        haptic: BrickHapticKind.selection,
        borderRadius: tokens.radius.pill,
        child: AnimatedContainer(
          duration: tokens.motion.standard,
          constraints: BoxConstraints(minHeight: tokens.spacing.minTapTarget),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
          decoration: BoxDecoration(
            color: on ? colors.primaryContainer : colors.surfaceContainerHigh,
            borderRadius: tokens.radius.pill,
            border: Border.all(color: on ? colors.primary : colors.outline),
          ),
          child: Text(
            (on ? l10n.captureAutoSnapOn : l10n.captureAutoSnapOff)
                .toUpperCase(),
            style: tokens.typography.mono.copyWith(
              color: on ? colors.primary : colors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
