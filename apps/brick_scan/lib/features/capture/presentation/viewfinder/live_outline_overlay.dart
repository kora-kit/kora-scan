import 'package:brick_scan/features/capture/domain/outline_tracker.dart';
import 'package:brick_scan/features/capture/presentation/live_outline.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class LiveOutlineOverlay extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(liveOutlineProvider.select((live) => live.outline));
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final corners = view.corners;
    final steady = view.status == OutlineStatus.steady;
    return Semantics(
      container: true,
      liveRegion: true,
      label: switch (view.status) {
        OutlineStatus.none => l10n.outlineNone,
        OutlineStatus.found => l10n.outlineFound,
        OutlineStatus.steady => l10n.outlineSteady,
      },
      child: corners == null || view.status == OutlineStatus.none
          ? const SizedBox.expand()
          : CustomPaint(
              size: Size.infinite,
              painter: _FractionOutlinePainter(
                corners: corners,
                color: steady ? tokens.colors.success : tokens.colors.primary,
                fill: steady ? tokens.colors.successContainer : null,
                width: steady ? tokens.spacing.xs : tokens.spacing.xxs,
              ),
            ),
    );
  }
}

class _FractionOutlinePainter extends CustomPainter {
  const new({
    required this.corners,
    required this.color,
    required this.fill,
    required this.width,
  });

  final PageCorners corners;
  final Color color;
  final Color? fill;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addPolygon([
        for (final corner in Corner.values)
          Offset(
            corners[corner].dx * size.width,
            corners[corner].dy * size.height,
          ),
      ], true);
    final fill = this.fill;
    if (fill != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = fill.withValues(alpha: fill.a / 2)
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_FractionOutlinePainter old) =>
      old.corners != corners ||
      old.color != color ||
      old.fill != fill ||
      old.width != width;
}
