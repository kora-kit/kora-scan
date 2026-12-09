import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_preview.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CaptureControls extends ConsumerWidget {
  const new({
    required this.capture,
    required this.onCapture,
    required this.onCancelRetake,
    required this.onFinish,
    required this.onDone,
    required this.onSkipBack,
    required this.onImport,
    super.key,
  });

  final CaptureState capture;
  final VoidCallback onCapture;
  final VoidCallback onCancelRetake;
  final VoidCallback onFinish;
  final VoidCallback onDone;
  final VoidCallback onSkipBack;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final retaking = capture.retaking;
    final count = capture.pages.length;
    final idle = !capture.storing;
    final aside = switch ((retaking, capture.idCard)) {
      (_?, _) => (l10n.captureKeepPage, Icons.undo_rounded, onCancelRetake),
      (null, true) when count > 0 => (
        l10n.captureCardSkipBack,
        Icons.skip_next_rounded,
        idle ? onSkipBack : null,
      ),
      _ => null,
    };
    final last = count == 0 ? null : capture.pages.last.fileId;
    final preview = last == null
        ? null
        : switch (ref.watch(capturePreviewProvider(last))) {
            AsyncData(value: Ok(:final value)) => MemoryImage(value),
            _ => null,
          };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (aside != null) ...[
          BrickButton(
            label: aside.$1,
            icon: aside.$2,
            variant: BrickButtonVariant.tonal,
            onPressed: aside.$3,
          ),
          SizedBox(height: spacing.sm),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            BrickIconButton(
              icon: Icons.photo_library_outlined,
              label: l10n.captureFromPhotos,
              shape: BrickIconButtonShape.square,
              onPressed: idle ? onImport : null,
            ),
            BrickShutter(
              label: switch ((retaking, capture.idCard, count)) {
                (final index?, _, _) => l10n.captureRetakeShutter(index + 1),
                (null, true, 0) => l10n.captureCardFront,
                (null, true, _) => l10n.captureCardBack,
                (null, false, _) => l10n.captureShutter,
              },
              showLabel: false,
              busy: capture.storing,
              armed: capture.autoCapture,
              onPressed: capture.full ? null : onCapture,
            ),
            BrickIconButton(
              icon: Icons.picture_as_pdf_outlined,
              label: capture.perCapture
                  ? l10n.captureMadeDone(count)
                  : l10n.captureFinish(count),
              shape: BrickIconButtonShape.square,
              badge: count == 0 ? null : '$count',
              image: preview,
              onPressed: count == 0 || !idle || retaking != null
                  ? null
                  : capture.perCapture
                  ? onDone
                  : onFinish,
            ),
          ],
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
