import 'dart:math' as math;
import 'dart:typed_data';

import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_controller.dart';
import 'package:brick_scan/features/documents/presentation/corner_handle.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

const double _magnification = 2;

class CornerCanvas extends StatefulWidget {
  const new({
    required this.image,
    required this.imageSize,
    required this.corners,
    required this.selected,
    required this.onBegin,
    required this.onMoveCorner,
    required this.onMoveEdge,
    required this.onSelect,
    required this.onNudge,
    super.key,
  });

  factory forEditor({
    required CornerEditorState editor,
    required CornerEditorController controller,
    Key? key,
  }) => CornerCanvas(
    key: key,
    image: editor.original,
    imageSize: Size(
      editor.page.width.toDouble(),
      editor.page.height.toDouble(),
    ),
    corners: editor.corners,
    selected: editor.selected,
    onBegin: controller.beginChange,
    onMoveCorner: controller.moveCorner,
    onMoveEdge: controller.moveEdge,
    onSelect: controller.select,
    onNudge: controller.nudge,
  );

  final Uint8List image;
  final Size imageSize;
  final PageCorners corners;
  final Corner? selected;
  final VoidCallback onBegin;
  final void Function(Corner corner, Offset to) onMoveCorner;
  final void Function(Corner from, Offset delta) onMoveEdge;
  final ValueChanged<Corner?> onSelect;
  final void Function(Corner corner, Offset direction, CornerStep step) onNudge;

  @override
  State<CornerCanvas> createState() => _CornerCanvasState();
}

class _CornerCanvasState extends State<CornerCanvas> {
  Corner? _dragging;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final target = tokens.spacing.minTapTarget;
    final page = widget.imageSize;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.min(
          (constraints.maxWidth - target) / page.width,
          (constraints.maxHeight - target) / page.height,
        );
        final corners = widget.corners;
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
                      widget.image,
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
                      onStart: widget.onBegin,
                      onDrag: (delta) =>
                          widget.onMoveEdge(corner, delta / scale),
                    ),
                  if (dragging != null)
                    _Magnifier(at: at(dragging), size: tokens.spacing.gridTile),
                  _CornerHandles(
                    corners: corners,
                    scale: scale,
                    imageSize: page,
                    selected: widget.selected,
                    onSelect: widget.onSelect,
                    onMoveCorner: widget.onMoveCorner,
                    onNudge: widget.onNudge,
                    onDragging: (corner) {
                      if (corner != null) widget.onBegin();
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
    required this.selected,
    required this.onSelect,
    required this.onMoveCorner,
    required this.onNudge,
    required this.onDragging,
  });

  final PageCorners corners;
  final double scale;
  final Size imageSize;
  final Corner? selected;
  final ValueChanged<Corner?> onSelect;
  final void Function(Corner corner, Offset to) onMoveCorner;
  final void Function(Corner corner, Offset direction, CornerStep step) onNudge;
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
              onTap: () => onSelect(selected == corner ? null : corner),
              onDragStart: () => onDragging(corner),
              onDragEnd: () => onDragging(null),
              onDrag: (delta) =>
                  onMoveCorner(corner, corners[corner] + delta / scale),
              onNudge: (direction, step) => onNudge(corner, direction, step),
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
