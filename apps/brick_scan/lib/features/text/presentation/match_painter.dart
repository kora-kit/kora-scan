import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:material_ui/material_ui.dart';

class MatchPainter extends CustomPainter {
  const new({
    required this.lines,
    required this.focused,
    required this.color,
    required this.width,
    required this.focusedWidth,
  });

  final List<FoundLine> lines;
  final FoundLine focused;
  final Color color;
  final double width;
  final double focusedWidth;

  @override
  void paint(Canvas canvas, Size size) {
    for (final line in lines) {
      canvas.drawRect(
        Rect.fromLTWH(
          line.x * size.width,
          line.y * size.height,
          line.width * size.width,
          line.height * size.height,
        ).inflate(width),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = line == focused ? focusedWidth : width,
      );
    }
  }

  @override
  bool shouldRepaint(MatchPainter old) =>
      old.lines != lines || old.focused != focused || old.color != color;
}
