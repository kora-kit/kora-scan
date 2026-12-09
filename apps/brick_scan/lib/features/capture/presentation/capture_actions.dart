import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class CaptureLiveActions extends StatelessWidget {
  const new({
    required this.capture,
    required this.onCapture,
    required this.onCancelRetake,
    required this.onFinish,
    required this.onDone,
    required this.onSkipBack,
    super.key,
  });

  final CaptureState capture;
  final VoidCallback onCapture;
  final VoidCallback onCancelRetake;
  final VoidCallback onFinish;
  final VoidCallback onDone;
  final VoidCallback onSkipBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final retaking = capture.retaking;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickButton(
          label: switch ((retaking, capture.idCard, capture.pages.length)) {
            (final index?, _, _) => l10n.captureRetakeShutter(index + 1),
            (null, true, 0) => l10n.captureCardFront,
            (null, true, _) => l10n.captureCardBack,
            (null, false, _) => l10n.captureShutter,
          },
          icon: Icons.photo_camera_outlined,
          loading: capture.storing,
          expand: true,
          onPressed: capture.full ? null : onCapture,
        ),
        if (retaking != null) ...[
          SizedBox(height: spacing.sm),
          BrickButton(
            label: l10n.captureKeepPage,
            variant: BrickButtonVariant.secondary,
            expand: true,
            onPressed: onCancelRetake,
          ),
        ] else if (capture.idCard && capture.pages.isNotEmpty) ...[
          SizedBox(height: spacing.sm),
          BrickButton(
            label: l10n.captureCardSkipBack,
            variant: BrickButtonVariant.secondary,
            icon: Icons.skip_next,
            expand: true,
            onPressed: capture.storing ? null : onSkipBack,
          ),
        ] else if (capture.perCapture && capture.pages.isNotEmpty) ...[
          SizedBox(height: spacing.sm),
          BrickButton(
            label: l10n.captureMadeDone(capture.pages.length),
            variant: BrickButtonVariant.secondary,
            icon: Icons.check,
            expand: true,
            onPressed: capture.storing ? null : onDone,
          ),
        ] else if (capture.pages.isNotEmpty) ...[
          SizedBox(height: spacing.sm),
          BrickButton(
            label: l10n.captureFinish(capture.pages.length),
            variant: BrickButtonVariant.secondary,
            icon: Icons.check,
            expand: true,
            onPressed: capture.storing ? null : onFinish,
          ),
        ],
      ],
    );
  }
}

class CaptureChoices extends StatelessWidget {
  const new({required this.onImport, this.primary, this.onPrimary, super.key});

  final String? primary;
  final VoidCallback? onPrimary;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = this.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (primary != null) ...[
          BrickButton(label: primary, onPressed: onPrimary),
          SizedBox(height: context.brick.spacing.sm),
        ],
        BrickButton(
          label: l10n.captureImportInstead,
          variant: BrickButtonVariant.secondary,
          icon: Icons.add_photo_alternate_outlined,
          onPressed: onImport,
        ),
      ],
    );
  }
}
