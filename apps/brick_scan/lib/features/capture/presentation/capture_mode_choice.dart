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
    return Center(
      child: BrickPillBar<CaptureMode>(
        pills: [
          BrickPill(
            value: CaptureMode.oneDocument,
            label: l10n.captureModeOneDocument,
          ),
          BrickPill(
            value: CaptureMode.documentPerCapture,
            label: l10n.captureModeDocumentPerCapture,
          ),
          BrickPill(value: CaptureMode.idCard, label: l10n.captureModeIdCard),
        ],
        selected: capture.mode,
        onChanged: capture.modeLocked ? null : controller.chooseMode,
      ),
    );
  }
}
