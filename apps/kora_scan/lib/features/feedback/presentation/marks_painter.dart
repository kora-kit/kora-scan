import 'package:flutter/widgets.dart';
import 'package:kora_scan/features/feedback/domain/feedback_picture.dart';
import 'package:kora_scan/features/feedback/domain/mark_drawing.dart';

class MarksPainter extends CustomPainter {
  const new({required this.marks, this.draft});

  final List<PictureMark> marks;
  final PictureMark? draft;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    drawMarks(canvas, size, [...marks, ?draft]);
  }

  @override
  bool shouldRepaint(MarksPainter oldDelegate) =>
      oldDelegate.marks != marks || oldDelegate.draft != draft;
}
