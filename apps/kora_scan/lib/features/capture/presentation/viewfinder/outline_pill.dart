import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/capture/domain/outline_tracker.dart';
import 'package:kora_scan/features/capture/presentation/live_outline.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class OutlinePill extends ConsumerWidget {
  const new({required this.turnOver, super.key});

  final bool turnOver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(liveOutlineProvider.select((live) => live.outline));
    final l10n = AppLocalizations.of(context);
    final corners = view.corners;
    if (corners == null || view.status == OutlineStatus.none) {
      return const SizedBox.shrink();
    }
    final (label, tone, icon) = switch (view) {
      OutlineView(fresh: false) => (
        turnOver ? l10n.captureCardTurnOver : l10n.captureNextPage,
        KoraTone.neutral,
        Icons.redo_rounded,
      ),
      OutlineView(status: OutlineStatus.steady) => (
        l10n.captureHoldStill,
        KoraTone.success,
        Icons.check_circle_rounded,
      ),
      OutlineView(settling: true) => (
        l10n.captureHoldStill,
        KoraTone.neutral,
        Icons.pan_tool_alt_outlined,
      ),
      _ => (
        l10n.captureStillLooking,
        KoraTone.neutral,
        Icons.center_focus_weak_rounded,
      ),
    };
    return IgnorePointer(
      child: Padding(
        padding: EdgeInsets.all(context.kora.spacing.sm),
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: Semantics(
            container: true,
            child: KoraStatusChip(
              key: ValueKey(label),
              label: label,
              tone: tone,
              icon: icon,
              live: true,
            ),
          ),
        ),
      ),
    );
  }
}
