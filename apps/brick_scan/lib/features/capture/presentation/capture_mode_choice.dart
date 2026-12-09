import 'package:brick_scan/features/capture/domain/capture_mode.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CaptureModeChoice extends ConsumerWidget {
  const new({required this.folderId, required this.capture, super.key});

  final String? folderId;
  final CaptureState capture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(captureControllerProvider(folderId).notifier);
    return BrickSegmentedChoice<CaptureMode>(
      segments: [
        BrickSegment(
          value: CaptureMode.oneDocument,
          label: l10n.captureModeOneDocument,
          icon: Icons.description_outlined,
        ),
        BrickSegment(
          value: CaptureMode.documentPerCapture,
          label: l10n.captureModeDocumentPerCapture,
          icon: Icons.library_books_outlined,
        ),
        BrickSegment(
          value: CaptureMode.idCard,
          label: l10n.captureModeIdCard,
          icon: Icons.badge_outlined,
        ),
      ],
      selected: capture.mode,
      onChanged: capture.modeLocked ? null : controller.chooseMode,
    );
  }
}
