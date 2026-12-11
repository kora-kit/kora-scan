import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class ScanEmblem extends StatelessWidget {
  const new({this.size, super.key});

  final double? size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size ?? tokens.spacing.xxxl * 2,
        child: CustomPaint(
          painter: ScanEmblemPainter(
            primary: tokens.colors.primary,
            ink: tokens.colors.onSurface,
          ),
        ),
      ),
    );
  }
}

class ScanEmblemPainter extends CustomPainter {
  const new({required this.primary, required this.ink});

  final Color primary;
  final Color ink;

  static const double _grid = 1024;
  static const double _sheetFill = 0.14;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _grid, size.height / _grid);
    final brackets = Path()
      ..moveTo(230, 330)
      ..lineTo(230, 230)
      ..lineTo(330, 230)
      ..moveTo(694, 230)
      ..lineTo(794, 230)
      ..lineTo(794, 330)
      ..moveTo(794, 694)
      ..lineTo(794, 794)
      ..lineTo(694, 794)
      ..moveTo(330, 794)
      ..lineTo(230, 794)
      ..lineTo(230, 694);
    final sheet = Path()
      ..moveTo(330, 290)
      ..lineTo(600, 290)
      ..lineTo(694, 384)
      ..lineTo(694, 734)
      ..lineTo(330, 734)
      ..close();
    final fold = Path()
      ..moveTo(600, 290)
      ..lineTo(600, 384)
      ..lineTo(694, 384);
    canvas
      ..drawPath(brackets, _stroke(primary, 38))
      ..drawPath(sheet, Paint()..color = ink.withValues(alpha: _sheetFill))
      ..drawPath(sheet, _stroke(ink, 30))
      ..drawPath(fold, _stroke(ink, 28))
      ..drawLine(
        const Offset(196, 512),
        const Offset(828, 512),
        _stroke(primary, 40),
      );
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(ScanEmblemPainter oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.ink != ink;
}
