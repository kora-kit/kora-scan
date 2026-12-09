import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/presentation/auto_capture_toggle.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_mode_choice.dart';
import 'package:brick_scan/features/capture/presentation/capture_tray.dart';
import 'package:brick_scan/features/capture/presentation/live_outline_overlay.dart';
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
        AutoCaptureToggle(folderId: folderId, on: capture.autoCapture),
        Expanded(
          child: ClipRRect(
            borderRadius: tokens.radius.card,
            child: ref
                .read(pageCameraProvider)
                .preview(overlay: const LiveOutlineOverlay()),
          ),
        ),
        if (capture.pages.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.sm),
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
