import 'dart:math' as math;

import 'package:brick_scan/features/documents/domain/page_trim.dart';
import 'package:brick_scan/features/editing/domain/trim_frame.dart';
import 'package:brick_scan/features/editing/presentation/trim_editor_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class TrimCanvas extends StatelessWidget {
  const new({required this.editor, required this.controller, super.key});

  final TrimEditorState editor;
  final TrimEditorController controller;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final target = tokens.spacing.minTapTarget;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final room = Size(
            math.max(constraints.maxWidth - target, 1),
            math.max(constraints.maxHeight - target, 1),
          );
          final width = math.min(room.width, room.height * editor.aspect);
          final box = Size(width, width / editor.aspect);
          return Center(
            child: SizedBox(
              width: box.width + target,
              height: box.height + target,
              child: Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.all(target / 2),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.memory(
                            editor.image,
                            fit: BoxFit.fill,
                            gaplessPlayback: true,
                            excludeFromSemantics: true,
                          ),
                        ),
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _FramePainter(
                              frame: editor.frame,
                              shade: tokens.colors.scrim,
                              line: tokens.colors.primary,
                              width: tokens.spacing.xxs,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: _Grips(
                      editor: editor,
                      box: box,
                      inset: target / 2,
                      controller: controller,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Grips extends StatelessWidget {
  const new({
    required this.editor,
    required this.box,
    required this.inset,
    required this.controller,
  });

  final TrimEditorState editor;
  final Size box;
  final double inset;
  final TrimEditorController controller;

  Offset _spot(TrimPart part) {
    final frame = editor.frame;
    final middleX = frame.x + frame.width / 2;
    final middleY = frame.y + frame.height / 2;
    final spot = switch (part) {
      TrimPart.frame => Offset(middleX, middleY),
      TrimPart.topLeft => Offset(frame.x, frame.y),
      TrimPart.topRight => Offset(frame.right, frame.y),
      TrimPart.bottomRight => Offset(frame.right, frame.bottom),
      TrimPart.bottomLeft => Offset(frame.x, frame.bottom),
      TrimPart.top => Offset(middleX, frame.y),
      TrimPart.right => Offset(frame.right, middleY),
      TrimPart.bottom => Offset(middleX, frame.bottom),
      TrimPart.left => Offset(frame.x, middleY),
    };
    return Offset(spot.dx * box.width + inset, spot.dy * box.height + inset);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final frame = editor.frame;
    final parts = [
      TrimPart.frame,
      if (editor.ratio == null) ...trimEdges,
      ...trimCorners,
    ];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: frame.x * box.width + inset,
          top: frame.y * box.height + inset,
          width: frame.width * box.width,
          height: frame.height * box.height,
          child: _Grip(
            label: l10n.trimFrame,
            selected: editor.selected == TrimPart.frame,
            dot: false,
            onTap: () => controller.select(
              editor.selected == TrimPart.frame ? null : TrimPart.frame,
            ),
            onDrag: (delta) => controller.drag(
              TrimPart.frame,
              Offset(delta.dx / box.width, delta.dy / box.height),
            ),
          ),
        ),
        for (final part in parts.skip(1))
          _Placed(
            center: _spot(part),
            child: _Grip(
              label: l10n.trimPartName(part),
              selected: editor.selected == part,
              dot: trimCorners.contains(part),
              onTap: () =>
                  controller.select(editor.selected == part ? null : part),
              onDrag: (delta) => controller.drag(
                part,
                Offset(delta.dx / box.width, delta.dy / box.height),
              ),
            ),
          ),
      ],
    );
  }
}

class _Placed extends StatelessWidget {
  const new({required this.center, required this.child});

  final Offset center;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final target = context.brick.spacing.minTapTarget;
    return Positioned(
      left: center.dx - target / 2,
      top: center.dy - target / 2,
      width: target,
      height: target,
      child: child,
    );
  }
}

class _Grip extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.dot,
    required this.onTap,
    required this.onDrag,
  });

  final String label;
  final bool selected;
  final bool dot;
  final VoidCallback onTap;
  final ValueChanged<Offset> onDrag;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final size = selected ? tokens.spacing.lg : tokens.spacing.md;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onPanUpdate: (details) => onDrag(details.delta),
        child: dot || selected
            ? Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.colors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: tokens.colors.onPrimary,
                      width: tokens.spacing.xxs,
                    ),
                  ),
                  child: SizedBox.square(dimension: size),
                ),
              )
            : const SizedBox.expand(),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  const new({
    required this.frame,
    required this.shade,
    required this.line,
    required this.width,
  });

  final PageTrim frame;
  final Color shade;
  final Color line;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final inside = Rect.fromLTWH(
      frame.x * size.width,
      frame.y * size.height,
      frame.width * size.width,
      frame.height * size.height,
    );
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(inside);
    canvas
      ..drawPath(outside, Paint()..color = shade)
      ..drawRect(
        inside,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.frame != frame ||
      old.shade != shade ||
      old.line != line ||
      old.width != width;
}

extension TrimPartName on AppLocalizations {
  String trimPartName(TrimPart part) => switch (part) {
    TrimPart.frame => trimFrame,
    TrimPart.topLeft => cornerTopLeft,
    TrimPart.topRight => cornerTopRight,
    TrimPart.bottomRight => cornerBottomRight,
    TrimPart.bottomLeft => cornerBottomLeft,
    TrimPart.top => edgeTop,
    TrimPart.right => edgeRight,
    TrimPart.bottom => edgeBottom,
    TrimPart.left => edgeLeft,
  };
}
