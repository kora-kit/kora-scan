import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_settings_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_text.dart';
import 'package:brick_scan/features/capture/presentation/session_look.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showCaptureSettings(BuildContext context, {bool torch = true}) =>
    BrickBottomSheet.show<void>(
      context: context,
      title: AppLocalizations.of(context).captureSettingsTitle,
      closeLabel: AppLocalizations.of(context).captureClose,
      grouped: true,
      builder: (_) => CaptureSettingsList(torch: torch),
    );

class CaptureSettingsList extends ConsumerWidget {
  const new({this.torch = true, super.key});

  final bool torch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings =
        ref.watch(captureSettingsControllerProvider).value ??
        const CaptureSettings();
    final controller = ref.read(captureSettingsControllerProvider.notifier);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickListSection(
          children: [
            BrickSwitchItem(
              title: l10n.captureAutoSwitch,
              subtitle: l10n.captureAutoSwitchHint,
              icon: Icons.motion_photos_auto_outlined,
              hue: BrickHue.cobalt,
              value: settings.autoCapture,
              onChanged: (on) => controller.setAutoCapture(on: on),
            ),
            BrickSwitchItem(
              title: l10n.captureGridSwitch,
              icon: Icons.grid_on_rounded,
              hue: BrickHue.lagoon,
              value: settings.grid,
              onChanged: (on) => controller.setGrid(on: on),
            ),
            BrickSwitchItem(
              title: l10n.captureImportEdgesSwitch,
              subtitle: l10n.captureImportEdgesHint,
              icon: Icons.crop_rounded,
              hue: BrickHue.amber,
              value: settings.findImportEdges,
              onChanged: (on) => controller.setFindImportEdges(on: on),
            ),
          ],
        ),
        BrickRadioGroup<SessionMode>(
          header: l10n.captureSessionHeader,
          value: settings.session,
          onChanged: controller.setSession,
          options: [
            BrickRadioOption(
              value: SessionMode.oneDocument,
              title: l10n.captureSessionOne,
              icon: Icons.description_outlined,
              hue: BrickHue.violet,
            ),
            BrickRadioOption(
              value: SessionMode.perCapture,
              title: l10n.captureSessionEach,
              icon: Icons.library_add_outlined,
              hue: BrickHue.green,
            ),
          ],
        ),
        if (torch)
          BrickRadioGroup<LightMode>(
            header: l10n.captureLightLabel,
            value: settings.light,
            onChanged: controller.setLight,
            options: [
              for (final light in LightMode.values)
                BrickRadioOption(value: light, title: l10n.captureLight(light)),
            ],
          ),
        BrickRadioGroup<PageLook>(
          header: l10n.captureLookHeader,
          value: ref.watch(sessionLookProvider) ?? settings.look,
          onChanged: controller.setLook,
          options: [
            for (final look in PageLook.values)
              BrickRadioOption(value: look, title: l10n.pageLook(look)),
          ],
        ),
      ],
    );
  }
}
