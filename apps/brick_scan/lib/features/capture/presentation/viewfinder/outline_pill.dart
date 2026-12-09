import 'package:brick_scan/features/capture/domain/outline_tracker.dart';
import 'package:brick_scan/features/capture/presentation/live_outline.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
        BrickTone.neutral,
        Icons.redo_rounded,
      ),
      OutlineView(status: OutlineStatus.steady) => (
        l10n.captureHoldStill,
        BrickTone.success,
        Icons.check_circle_rounded,
      ),
      OutlineView(settling: true) => (
        l10n.captureHoldStill,
        BrickTone.neutral,
        Icons.pan_tool_alt_outlined,
      ),
      _ => (
        l10n.captureStillLooking,
        BrickTone.neutral,
        Icons.center_focus_weak_rounded,
      ),
    };
    final centre = Corner.values
        .map((corner) => corners[corner] / Corner.values.length.toDouble())
        .reduce((sum, part) => sum + part);
    return IgnorePointer(
      child: Padding(
        padding: EdgeInsets.all(context.brick.spacing.sm),
        child: Align(
          alignment: FractionalOffset(
            centre.dx.clamp(0, 1).toDouble(),
            centre.dy.clamp(0, 1).toDouble(),
          ),
          child: Semantics(
            container: true,
            child: BrickStatusChip(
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
