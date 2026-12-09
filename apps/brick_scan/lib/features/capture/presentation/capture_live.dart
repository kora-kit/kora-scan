import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/presentation/auto_capture_toggle.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_mode_choice.dart';
import 'package:brick_scan/features/capture/presentation/capture_tray.dart';
import 'package:brick_scan/features/capture/presentation/live_outline_overlay.dart';
import 'package:brick_scan/features/capture/presentation/outline_status_chip.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CaptureLive extends ConsumerWidget {
  const new({
    super.key,
    required this.folderId,
    required this.capture,
    required this.controls,
  });

  final String? folderId;
  final CaptureState capture;
  final Widget controls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.brick;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.spacing.md,
            tokens.spacing.sm,
            tokens.spacing.sm,
            tokens.spacing.sm,
          ),
          child: _TopBar(folderId: folderId, autoCapture: capture.autoCapture),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.sm),
            child: ClipRRect(
              borderRadius: tokens.radius.card,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ref
                      .read(pageCameraProvider)
                      .preview(overlay: const LiveOutlineOverlay()),
                  PositionedDirectional(
                    top: tokens.spacing.md,
                    start: tokens.spacing.md,
                    end: tokens.spacing.md,
                    child: const Align(
                      alignment: Alignment.topCenter,
                      child: OutlineStatusChip(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (capture.pages.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.spacing.md,
              tokens.spacing.sm,
              tokens.spacing.md,
              0,
            ),
            child: CaptureTray(
              folderId: folderId,
              pages: capture.pages,
              documentIds: capture.perCapture ? capture.documentIds : const [],
            ),
          ),
        SizedBox(height: tokens.spacing.sm),
        CaptureModeChoice(folderId: folderId, capture: capture),
        Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.spacing.lg,
            tokens.spacing.sm,
            tokens.spacing.lg,
            tokens.spacing.md,
          ),
          child: controls,
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const new({required this.folderId, required this.autoCapture});

  final String? folderId;
  final bool autoCapture;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        AutoCaptureToggle(folderId: folderId, on: autoCapture),
        const Spacer(),
        BrickIconButton(
          icon: Icons.close_rounded,
          label: l10n.captureClose,
          onPressed: () => Navigator.maybePop(context),
        ),
      ],
    );
  }
}
