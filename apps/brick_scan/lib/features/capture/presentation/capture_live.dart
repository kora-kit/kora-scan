import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/presentation/auto_capture_toggle.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_mode_choice.dart';
import 'package:brick_scan/features/capture/presentation/capture_tray.dart';
import 'package:brick_scan/features/capture/presentation/live_outline_overlay.dart';
import 'package:brick_scan/features/capture/presentation/outline_status_chip.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CaptureLive extends ConsumerWidget {
  const new({super.key, required this.folderId, required this.capture});

  final String? folderId;
  final CaptureState capture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.brick;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CaptureModeChoice(folderId: folderId, capture: capture),
        SizedBox(height: tokens.spacing.xs),
        Expanded(
          child: ClipRRect(
            borderRadius: tokens.radius.large,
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
        SizedBox(height: tokens.spacing.xs),
        AutoCaptureToggle(folderId: folderId, on: capture.autoCapture),
        if (capture.pages.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.xs),
          CaptureTray(
            folderId: folderId,
            pages: capture.pages,
            documentIds: capture.perCapture ? capture.documentIds : const [],
          ),
        ],
      ],
    );
  }
}
