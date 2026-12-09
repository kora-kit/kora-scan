import 'package:brick_scan/features/capture/domain/outline_tracker.dart';
import 'package:brick_scan/features/capture/presentation/live_outline.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class OutlineStatusChip extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(liveOutlineProvider.select((view) => view.status));
    return ExcludeSemantics(
      child: switch (status) {
        OutlineStatus.none => BrickStatusChip(
          label: l10n.captureStatusSearching,
          icon: Icons.center_focus_weak_rounded,
        ),
        OutlineStatus.found => BrickStatusChip(
          label: l10n.captureStatusFound,
          tone: BrickTone.warning,
        ),
        OutlineStatus.steady => BrickStatusChip(
          label: l10n.captureStatusLocked,
          tone: BrickTone.success,
          icon: Icons.check_circle_rounded,
        ),
      },
    );
  }
}
