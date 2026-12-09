import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:flutter/widgets.dart';

class MarkupPainter extends CustomPainter {
  const new({
    required this.markings,
    required this.colours,
    required this.selected,
    required this.selectedColour,
    required this.pinSize,
    this.draft,
  });

  final List<Marking> markings;
  final List<MarkColour> colours;
  final String? selected;
  final Color selectedColour;
  final double pinSize;
  final Marking? draft;

  Color _colour(Marking marking) {
    final kind = marking.kind == MarkingKind.highlight
        ? MarkingKind.highlight
        : MarkingKind.pen;
    for (final colour in colours) {
      if (colour.kind == kind && colour.name == marking.colour) {
        return Color.fromARGB(
          marking.kind == MarkingKind.highlight
              ? (255 * highlightStrength).round()
              : 255,
          colour.red,
          colour.green,
          colour.blue,
        );
      }
    }
    return selectedColour;
  }

  void _stroke(Canvas canvas, Size size, Marking marking, {Color? colour}) {
    final width = (marking.width ?? penWidths.first) * size.width;
    final paint = Paint()
      ..color = colour ?? _colour(marking)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = colour == null ? width : width + pinSize / 4
      ..blendMode = marking.kind == MarkingKind.highlight && colour == null
          ? BlendMode.multiply
          : BlendMode.srcOver;
    final first = marking.points.first;
    final path = Path()..moveTo(first.x * size.width, first.y * size.height);
    for (final point in marking.points) {
      path.lineTo(point.x * size.width, point.y * size.height);
    }
    canvas.drawPath(path, paint);
  }

  void _pin(Canvas canvas, Size size, Marking marking, {required bool ring}) {
    final at = marking.at;
    if (at == null) return;
    final centre = Offset(at.x * size.width, at.y * size.height);
    if (ring) {
      canvas.drawCircle(
        centre,
        pinSize / 2 + pinSize / 6,
        Paint()..color = selectedColour,
      );
    }
    canvas.drawCircle(centre, pinSize / 2, Paint()..color = _colour(marking));
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final marking in [...markings, ?draft]) {
      final isSelected = marking.id == selected && draft != marking;
      if (marking.kind == MarkingKind.note) {
        _pin(canvas, size, marking, ring: isSelected);
      } else if (marking.points.isNotEmpty) {
        if (isSelected) {
          _stroke(canvas, size, marking, colour: selectedColour);
        }
        _stroke(canvas, size, marking);
      }
    }
  }

  @override
  bool shouldRepaint(MarkupPainter oldDelegate) =>
      oldDelegate.markings != markings ||
      oldDelegate.draft != draft ||
      oldDelegate.selected != selected ||
      oldDelegate.colours != colours;
}
