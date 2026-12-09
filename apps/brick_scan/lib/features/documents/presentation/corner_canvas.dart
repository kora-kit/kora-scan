import 'dart:math' as math;

import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_controller.dart';
import 'package:brick_scan/features/documents/presentation/corner_handle.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const double _magnification = 2;

class CornerCanvas extends ConsumerStatefulWidget {
  const new({required this.documentId, required this.editor, super.key});

  final String documentId;
  final CornerEditorState editor;

  @override
  ConsumerState<CornerCanvas> createState() => _CornerCanvasState();
}

class _CornerCanvasState extends ConsumerState<CornerCanvas> {
  Corner? _dragging;

  CornerEditorController get _controller => ref.read(
    cornerEditorControllerProvider(
      widget.documentId,
      widget.editor.page.id,
      widget.editor.back,
    ).notifier,
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final target = tokens.spacing.minTapTarget;
    final page = widget.editor.page;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.min(
          (constraints.maxWidth - target) / page.width,
          (constraints.maxHeight - target) / page.height,
        );
        final corners = widget.editor.corners;
        Offset at(Corner corner) => corners[corner] * scale;
        final dragging = _dragging;
        return Center(
          child: SizedBox(
            width: page.width * scale + target,
            height: page.height * scale + target,
            child: Padding(
              padding: EdgeInsets.all(target / 2),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Image.memory(
                      widget.editor.original,
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _OutlinePainter(
                        points: [for (final c in Corner.values) at(c)],
                        color: tokens.colors.primary,
                        width: tokens.spacing.xxs,
                      ),
                    ),
                  ),
                  for (final corner in Corner.values)
                    _EdgeGrip(
                      from: at(corner),
                      to: at(
                        Corner.values[(corner.index + 1) %
                            Corner.values.length],
                      ),
                      size: target,
                      onStart: _controller.beginChange,
                      onDrag: (delta) =>
                          _controller.moveEdge(corner, delta / scale),
                    ),
                  if (dragging != null)
                    _Magnifier(at: at(dragging), size: tokens.spacing.gridTile),
                  _CornerHandles(
                    corners: corners,
                    scale: scale,
                    imageSize: Size(
                      page.width.toDouble(),
                      page.height.toDouble(),
                    ),
                    controller: _controller,
                    selected: widget.editor.selected,
                    onDragging: (corner) {
                      if (corner != null) _controller.beginChange();
                      setState(() => _dragging = corner);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CornerHandles extends StatelessWidget {
  const new({
    required this.corners,
    required this.scale,
    required this.imageSize,
    required this.controller,
    required this.selected,
    required this.onDragging,
  });

  final PageCorners corners;
  final double scale;
  final Size imageSize;
  final CornerEditorController controller;
  final Corner? selected;
  final ValueChanged<Corner?> onDragging;

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final corner in Corner.values)
            CornerHandle(
              corner: corner,
              center: corners[corner] * scale,
              position: corners[corner],
              imageSize: imageSize,
              selected: selected == corner,
              onTap: () =>
                  controller.select(selected == corner ? null : corner),
              onDragStart: () => onDragging(corner),
              onDragEnd: () => onDragging(null),
              onDrag: (delta) => controller.moveCorner(
                corner,
                corners[corner] + delta / scale,
              ),
              onNudge: (direction, step) =>
                  controller.nudge(corner, direction, step),
            ),
        ],
      ),
    );
  }
}

class _EdgeGrip extends StatelessWidget {
  const new({
    required this.from,
    required this.to,
    required this.size,
    required this.onStart,
    required this.onDrag,
  });

  final Offset from;
  final Offset to;
  final double size;
  final VoidCallback onStart;
  final ValueChanged<Offset> onDrag;

  @override
  Widget build(BuildContext context) {
    final middle = (from + to) / 2;
    return Positioned(
      left: middle.dx - size / 2,
      top: middle.dy - size / 2,
      width: size,
      height: size,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (_) => onStart(),
          onPanUpdate: (details) => onDrag(details.delta),
        ),
      ),
    );
  }
}

class _Magnifier extends StatelessWidget {
  const new({required this.at, required this.size});

  final Offset at;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final lift = size + tokens.spacing.lg;
    return Positioned(
      left: at.dx - size / 2,
      top: at.dy - lift,
      child: IgnorePointer(
        child: RawMagnifier(
          size: Size.square(size),
          magnificationScale: _magnification,
          focalPointOffset: Offset(0, lift - size / 2),
          decoration: MagnifierDecoration(
            shape: CircleBorder(
              side: BorderSide(
                color: tokens.colors.primary,
                width: tokens.spacing.xxs,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlinePainter extends CustomPainter {
  const new({required this.points, required this.color, required this.width});

  final List<Offset> points;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    canvas.drawPath(Path()..addPolygon(points, true), paint);
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.color != color || old.width != width || !_same(old.points, points);

  static bool _same(List<Offset> a, List<Offset> b) =>
      a.length == b.length &&
      [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((same) => same);
}
