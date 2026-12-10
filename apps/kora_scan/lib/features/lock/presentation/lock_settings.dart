import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/lock/domain/app_lock.dart';
import 'package:kora_scan/features/lock/presentation/lock_controller.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class LockSettings extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final lock = ref.watch(lockControllerProvider);
    final controller = ref.read(lockControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KoraSwitchItem(
          title: l10n.lockSetting,
          subtitle: lock.available
              ? l10n.lockSettingHint
              : l10n.lockSettingUnavailable,
          icon: Icons.lock_outline,
          hue: KoraHue.amber,
          value: lock.on,
          onChanged: lock.available
              ? (on) => controller.setOn(l10n.lockReason, on: on)
              : null,
        ),
        if (lock.on)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md,
              vertical: spacing.sm,
            ),
            child: Semantics(
              label: l10n.lockDelayLabel,
              container: true,
              child: KoraSegmentedChoice<LockDelay>(
                segments: [
                  KoraSegment(
                    value: LockDelay.atOnce,
                    label: l10n.lockDelayAtOnce,
                  ),
                  KoraSegment(
                    value: LockDelay.oneMinute,
                    label: l10n.lockDelayMinutes(1),
                  ),
                  KoraSegment(
                    value: LockDelay.fiveMinutes,
                    label: l10n.lockDelayMinutes(5),
                  ),
                ],
                selected: lock.delay,
                onChanged: controller.setDelay,
              ),
            ),
          ),
      ],
    );
  }
}
