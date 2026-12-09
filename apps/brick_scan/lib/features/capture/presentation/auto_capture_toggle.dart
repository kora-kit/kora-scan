import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AutoCaptureToggle extends ConsumerWidget {
  const new({required this.folderId, required this.on, super.key});

  final String? folderId;
  final bool on;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(captureControllerProvider(folderId).notifier);
    return Semantics(
      toggled: on,
      liveRegion: true,
      child: BrickListItem(
        title: l10n.autoCapture,
        subtitle: on ? l10n.autoCaptureWaiting : l10n.autoCaptureOff,
        icon: Icons.motion_photos_auto_outlined,
        trailing: Icon(on ? Icons.toggle_on : Icons.toggle_off_outlined),
        onTap: () => controller.setAutoCapture(on: !on),
      ),
    );
  }
}
