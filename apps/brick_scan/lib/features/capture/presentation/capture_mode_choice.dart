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
    final spacing = context.brick.spacing;
    final controller = ref.read(captureControllerProvider(folderId).notifier);
    final modes = [
      (
        CaptureMode.oneDocument,
        l10n.captureModeOneDocument,
        Icons.description_outlined,
      ),
      (
        CaptureMode.documentPerCapture,
        l10n.captureModeDocumentPerCapture,
        Icons.library_books_outlined,
      ),
      (CaptureMode.idCard, l10n.captureModeIdCard, Icons.badge_outlined),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(vertical: spacing.xs),
      child: Row(
        children: [
          for (final (mode, label, icon) in modes) ...[
            BrickChip(
              label: label,
              icon: icon,
              selected: capture.mode == mode,
              onTap: capture.modeLocked || capture.mode == mode
                  ? null
                  : () => controller.chooseMode(mode),
            ),
            SizedBox(width: spacing.sm),
          ],
        ],
      ),
    );
  }
}
