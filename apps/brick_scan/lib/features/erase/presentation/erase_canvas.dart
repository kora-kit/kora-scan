import 'dart:math' as math;

import 'package:brick_scan/features/erase/domain/erase_stroke.dart';
import 'package:brick_scan/features/erase/presentation/erase_controller.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EraseCanvas extends ConsumerStatefulWidget {
  const new({required this.pageId, required this.page, super.key});

  final String pageId;
  final SignPage page;

  @override
  ConsumerState<EraseCanvas> createState() => _EraseCanvasState();
}

class _EraseCanvasState extends ConsumerState<EraseCanvas> {
  List<ErasePoint> _path = const [];

  EraseController get _controller =>
      ref.read(eraseControllerProvider(widget.pageId).notifier);

  ErasePoint _at(Offset position, Size size) => (
    x: (position.dx / size.width).clamp(0.0, 1.0),
    y: (position.dy / size.height).clamp(0.0, 1.0),
  );

  void _end() {
    final path = _path;
    setState(() => _path = const []);
    _controller.stroke(path);
  }

  @override
  Widget build(BuildContext context) {
    final erase = ref.watch(eraseControllerProvider(widget.pageId));
    final tokens = context.brick;
    final gap = tokens.spacing.sm;
    final page = widget.page;
    final locked = erase.applied || erase.working;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math
            .max(
              0,
              math.min(
                (constraints.maxWidth - gap) / page.width,
                (constraints.maxHeight - gap) / page.height,
              ),
            )
            .toDouble();
        final size = Size(page.width * scale, page.height * scale);
        return Center(
          child: SizedBox.fromSize(
            size: size,
            child: Semantics(
              label: AppLocalizations.of(context).erasePageLabel,
              value: AppLocalizations.of(context)
                  .erasePaintedCount(erase.strokes.length),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: locked
                    ? null
                    : (details) => _controller.stroke([
                        _at(details.localPosition, size),
                      ]),
                onPanStart: locked
                    ? null
                    : (details) => setState(
                        () => _path = [_at(details.localPosition, size)],
                      ),
                onPanUpdate: locked
                    ? null
                    : (details) => setState(
                        () => _path = [
                          ..._path,
                          _at(details.localPosition, size),
                        ],
                      ),
                onPanEnd: locked ? null : (_) => _end(),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      (erase.shown ?? page).bytes,
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
                    if (!erase.applied)
                      CustomPaint(
                        painter: _MaskPainter(
                          strokes: erase.strokes,
                          drawing: _path.isEmpty
                              ? null
                              : EraseStroke(width: erase.brush, points: _path),
                          rubbing: erase.tool == EraseTool.unpaint,
                          mask: tokens.colors.scrim,
                          outline: tokens.colors.primary,
                          box: erase.boxStroke,
                          hairline: tokens.spacing.hairline,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MaskPainter extends CustomPainter {
  const new({
    required this.strokes,
    required this.drawing,
    required this.rubbing,
    required this.mask,
    required this.outline,
    required this.box,
    required this.hairline,
  });

  final List<EraseStroke> strokes;
  final EraseStroke? drawing;
  final bool rubbing;
  final Color mask;
  final Color outline;
  final EraseStroke? box;
  final double hairline;

  Path _path(EraseStroke stroke, Size size) {
    final first = stroke.points.first;
    final path = Path()..moveTo(first.x * size.width, first.y * size.height);
    for (final point in stroke.points) {
      path.lineTo(point.x * size.width, point.y * size.height);
    }
    return path;
  }

  Paint _paint(
    EraseStroke stroke,
    Size size,
    Color color, {
    double extra = 0,
  }) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = stroke.width * size.width + extra;

  @override
  void paint(Canvas canvas, Size size) {
    final box = this.box;
    if (box != null) {
      canvas.drawPath(
        _path(box, size),
        _paint(box, size, outline, extra: hairline * 4),
      );
    }
    canvas.saveLayer(Offset.zero & size, Paint()..color = mask);
    final solid = mask.withValues(alpha: 1);
    final drawing = this.drawing;
    for (final stroke in [...strokes, if (!rubbing) ?drawing]) {
      if (stroke.points.isEmpty) continue;
      canvas.drawPath(_path(stroke, size), _paint(stroke, size, solid));
    }
    canvas.restore();
    if (rubbing && drawing != null) {
      canvas.drawPath(
        _path(drawing, size),
        _paint(drawing, size, outline)
          ..strokeWidth = hairline * 2
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_MaskPainter oldDelegate) =>
      oldDelegate.strokes != strokes ||
      oldDelegate.drawing != drawing ||
      oldDelegate.box != box ||
      oldDelegate.rubbing != rubbing;
}
