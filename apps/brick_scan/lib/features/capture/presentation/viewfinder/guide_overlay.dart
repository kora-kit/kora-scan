import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

const double idOneAspect = 85.6 / 53.98;
const _cardWidthShare = 0.8;
const _dash = 3;

class GuideOverlay extends StatelessWidget {
  const new({required this.guide, required this.grid, super.key});

  final CaptureGuide guide;
  final bool grid;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _GuidePainter(
          guide: guide,
          grid: grid,
          frame: tokens.colors.onSurface,
          lines: tokens.colors.separator,
          stroke: tokens.spacing.xxs,
          radius: tokens.radius.card.topLeft,
        ),
      ),
    );
  }
}

class _GuidePainter extends CustomPainter {
  const new({
    required this.guide,
    required this.grid,
    required this.frame,
    required this.lines,
    required this.stroke,
    required this.radius,
  });

  final CaptureGuide guide;
  final bool grid;
  final Color frame;
  final Color lines;
  final double stroke;
  final Radius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    if (grid) {
      pen.color = lines;
      for (var third = 1; third < 3; third++) {
        final x = size.width * third / 3;
        final y = size.height * third / 3;
        canvas
          ..drawLine(Offset(x, 0), Offset(x, size.height), pen)
          ..drawLine(Offset(0, y), Offset(size.width, y), pen);
      }
    }
    pen.color = frame;
    switch (guide) {
      case CaptureGuide.idCard || CaptureGuide.businessCard:
        final width = size.width * _cardWidthShare;
        final card = Rect.fromCenter(
          center: size.center(Offset.zero),
          width: width,
          height: width / idOneAspect,
        );
        canvas.drawRRect(RRect.fromRectAndRadius(card, radius), pen);
      case CaptureGuide.book:
        final x = size.width / 2;
        final step = stroke * _dash * 2;
        for (var y = 0.0; y < size.height; y += step * 2) {
          canvas.drawLine(Offset(x, y), Offset(x, y + step), pen);
        }
      case CaptureGuide.document:
        break;
    }
  }

  @override
  bool shouldRepaint(_GuidePainter old) =>
      old.guide != guide ||
      old.grid != grid ||
      old.frame != frame ||
      old.lines != lines ||
      old.stroke != stroke;
}
