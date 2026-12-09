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
    final retaking = capture.retaking;
    final count = capture.pages.length;
    final secondary = switch ((retaking, capture.idCard, capture.perCapture)) {
      (_?, _, _) => (l10n.captureKeepPage, Icons.undo_rounded, onCancelRetake),
      (null, true, _) when count > 0 => (
        l10n.captureCardSkipBack,
        Icons.skip_next_rounded,
        capture.storing ? null : onSkipBack,
      ),
      (null, false, true) when count > 0 => (
        l10n.captureMadeDone(count),
        Icons.check_rounded,
        capture.storing ? null : onDone,
      ),
      (null, false, false) when count > 0 => (
        l10n.captureFinish(count),
        Icons.check_rounded,
        capture.storing ? null : onFinish,
      ),
      _ => null,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: count == 0
              ? const SizedBox.shrink()
              : Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Padding(
                    padding: EdgeInsets.only(top: context.brick.spacing.lg),
                    child: BrickStatusChip(
                      label: l10n.capturePagesSoFar(count),
                      icon: Icons.layers_outlined,
                    ),
                  ),
                ),
        ),
        BrickShutter(
          label: switch ((retaking, capture.idCard, count)) {
            (final index?, _, _) => l10n.captureRetakeShutter(index + 1),
            (null, true, 0) => l10n.captureCardFront,
            (null, true, _) => l10n.captureCardBack,
            (null, false, _) => l10n.captureShutter,
          },
          busy: capture.storing,
          armed: capture.autoCapture,
          onPressed: capture.full ? null : onCapture,
        ),
        Expanded(
          child: secondary == null
              ? const SizedBox.shrink()
              : Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: BrickRoundButton(
                    icon: secondary.$2,
                    label: secondary.$1,
                    tone: retaking == null
                        ? BrickRoundTone.success
                        : BrickRoundTone.neutral,
                    onPressed: secondary.$3,
                  ),
                ),
        ),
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
