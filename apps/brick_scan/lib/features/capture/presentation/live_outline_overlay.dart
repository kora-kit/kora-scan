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
    final view = ref.watch(liveOutlineProvider);
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final corners = view.corners;
    return Semantics(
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
                color: view.status == OutlineStatus.steady
                    ? tokens.colors.success
                    : tokens.colors.primary,
                width: tokens.spacing.xxs,
              ),
            ),
    );
  }
}

class _FractionOutlinePainter extends CustomPainter {
  const new({required this.corners, required this.color, required this.width});

  final PageCorners corners;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      for (final corner in Corner.values)
        Offset(
          corners[corner].dx * size.width,
          corners[corner].dy * size.height,
        ),
    ];
    canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_FractionOutlinePainter old) =>
      old.corners != corners || old.color != color || old.width != width;
}
