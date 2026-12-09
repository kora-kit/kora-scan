import 'package:brick_scan/features/finder/domain/found_photo.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class FinderTile extends StatelessWidget {
  const new({required this.photo, super.key});

  final FoundPhoto photo;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return ColoredBox(
      color: tokens.colors.surfaceContainer,
      child: Center(
        child: AspectRatio(
          aspectRatio: photo.outline.aspect,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.memory(
                photo.thumbnail,
                fit: BoxFit.fill,
                gaplessPlayback: true,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) =>
                    Icon(Icons.image_outlined, color: tokens.colors.muted),
              ),
              CustomPaint(
                painter: _OutlinePainter(
                  corners: photo.outline.corners,
                  color: tokens.colors.primary,
                  width: tokens.spacing.hairline * 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutlinePainter extends CustomPainter {
  const new({required this.corners, required this.color, required this.width});

  final List<OutlinePoint> corners;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (corners.isEmpty) return;
    final path = Path()
      ..addPolygon([
        for (final corner in corners)
          Offset(corner.x * size.width, corner.y * size.height),
      ], true);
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
  bool shouldRepaint(_OutlinePainter oldDelegate) =>
      oldDelegate.corners != corners || oldDelegate.color != color;
}
