import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_state.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class CaptureGuideExtras extends StatelessWidget {
  const new({
    required this.capture,
    required this.settings,
    required this.rightFirst,
    required this.onSkipBack,
    required this.onRetakeFront,
    required this.onRightFirst,
    super.key,
  });

  final CaptureState capture;
  final CaptureSettings settings;
  final bool rightFirst;
  final VoidCallback onSkipBack;
  final VoidCallback onRetakeFront;
  final ValueChanged<bool> onRightFirst;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final idle = !capture.storing;
    return switch (settings.guide) {
      CaptureGuide.idCard => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrickSteps(
            labels: [l10n.captureCardStepFront, l10n.captureCardStepBack],
            current: capture.cardFront == null ? 0 : 1,
            semanticLabel: l10n.captureCardSteps,
          ),
          if (capture.cardFront != null) ...[
            SizedBox(height: spacing.xs),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: spacing.sm,
              runSpacing: spacing.xs,
              children: [
                BrickButton(
                  label: l10n.captureCardRetakeFront,
                  icon: Icons.replay_rounded,
                  variant: BrickButtonVariant.quiet,
                  size: BrickButtonSize.small,
                  onPressed: idle ? onRetakeFront : null,
                ),
                BrickButton(
                  label: l10n.captureCardSkipBack,
                  icon: Icons.skip_next_rounded,
                  variant: BrickButtonVariant.secondary,
                  size: BrickButtonSize.small,
                  onPressed: idle ? onSkipBack : null,
                ),
              ],
            ),
          ],
        ],
      ),
      CaptureGuide.book => Semantics(
        toggled: rightFirst,
        button: true,
        label: l10n.captureBookRightFirst,
        excludeSemantics: true,
        onTap: () => onRightFirst(!rightFirst),
        child: BrickChip(
          label: l10n.captureBookRightFirst,
          icon: Icons.swap_horiz_rounded,
          selected: rightFirst,
          onTap: () => onRightFirst(!rightFirst),
        ),
      ),
      CaptureGuide.businessCard => BrickStatusChip(
        label: l10n.captureBusinessHint,
        icon: Icons.contact_mail_outlined,
      ),
      CaptureGuide.document => const SizedBox.shrink(),
    };
  }
}
