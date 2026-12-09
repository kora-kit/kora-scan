import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/presentation/ink_look.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

const double _baselineAt = 0.72;
const double _baselineInset = 0.06;

class SignaturePadSurface extends StatelessWidget {
  const new({
    required this.strokes,
    required this.weight,
    required this.ink,
    required this.onStart,
    required this.onExtend,
    required this.onEnd,
    super.key,
  });

  final List<InkStroke> strokes;
  final PenWeight weight;
  final InkColour ink;
  final ValueChanged<PointerDownEvent> onStart;
  final ValueChanged<PointerMoveEvent> onExtend;
  final ValueChanged<PointerEvent> onEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return Semantics(
      label: l10n.signaturePadLabel,
      hint: l10n.signaturePadBaseline,
      child: ClipRRect(
        borderRadius: tokens.radius.card,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: paperColors.surfaceRaised,
            border: Border.all(color: tokens.colors.outline),
            borderRadius: tokens.radius.card,
          ),
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: onStart,
            onPointerMove: onExtend,
            onPointerUp: onEnd,
            onPointerCancel: onEnd,
            child: CustomPaint(
              painter: _InkPainter(
                strokes: strokes,
                width: weight.width,
                color: ink.onPaper,
                baseline: paperColors.outline,
                baselineWidth: tokens.spacing.hairline,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _InkPainter extends CustomPainter {
  const new({
    required this.strokes,
    required this.width,
    required this.color,
    required this.baseline,
    required this.baselineWidth,
  });

  final List<InkStroke> strokes;
  final double width;
  final Color color;
  final Color baseline;
  final double baselineWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * _baselineAt;
    final inset = size.width * _baselineInset;
    canvas.drawLine(
      Offset(inset, y),
      Offset(size.width - inset, y),
      Paint()
        ..color = baseline
        ..strokeWidth = baselineWidth,
    );
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      for (var i = 0; i < stroke.length; i++) {
        final from = stroke[i == 0 ? 0 : i - 1];
        final to = stroke[i];
        paint.strokeWidth = width * (0.5 + to.pressure);
        canvas.drawLine(Offset(from.x, from.y), Offset(to.x, to.y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_InkPainter oldDelegate) => true;
}
