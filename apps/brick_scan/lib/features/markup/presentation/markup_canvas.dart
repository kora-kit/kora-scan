import 'dart:math' as math;

import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/presentation/marking_node.dart';
import 'package:brick_scan/features/markup/presentation/markup_controller.dart';
import 'package:brick_scan/features/markup/presentation/markup_painter.dart';
import 'package:brick_scan/features/markup/presentation/note_sheet.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _draftId = 'draft';

Future<void> openNote(
  BuildContext context,
  MarkupController controller,
  Marking note,
) async {
  final answer = await NoteSheet.show(context, initial: note.note);
  if (answer == null) return;
  final text = answer.text;
  if (answer.delete) {
    await controller.remove(note.id);
  } else if (text != null) {
    await controller.editNote(note.id, text);
  }
}

class MarkupCanvas extends ConsumerStatefulWidget {
  const new({required this.pageId, required this.page, super.key});

  final String pageId;
  final SignPage page;

  @override
  ConsumerState<MarkupCanvas> createState() => _MarkupCanvasState();
}

class _MarkupCanvasState extends ConsumerState<MarkupCanvas> {
  List<MarkPoint> _drawn = const [];
  Offset _dragged = Offset.zero;

  MarkupController get _controller =>
      ref.read(markupControllerProvider(widget.pageId).notifier);

  MarkPoint _at(Offset position, Size size) => (
    x: (position.dx / size.width).clamp(0.0, 1.0),
    y: (position.dy / size.height).clamp(0.0, 1.0),
  );

  Future<void> _tap(Offset position, Size size, MarkupState markup) async {
    final point = _at(position, size);
    final controller = _controller;
    switch (markup.tool) {
      case MarkTool.highlight || MarkTool.pen:
        await controller.draw([point]);
      case MarkTool.note:
        final pin = controller.nearest(point, notesOnly: true);
        if (pin != null) {
          await openNote(context, controller, pin);
          return;
        }
        final answer = await NoteSheet.show(context);
        final text = answer?.text;
        if (text != null) await controller.addNote(point, text);
      case MarkTool.move:
        controller.select(controller.nearest(point)?.id);
      case MarkTool.remove:
        final hit = controller.nearest(point);
        if (hit != null) await controller.remove(hit.id);
    }
  }

  void _start(Offset position, Size size, MarkupState markup) {
    if (markup.draws) setState(() => _drawn = [_at(position, size)]);
    if (markup.tool == MarkTool.move && markup.selected == null) {
      _controller.select(_controller.nearest(_at(position, size))?.id);
    }
  }

  void _update(DragUpdateDetails details, Size size, MarkupState markup) {
    if (markup.draws) {
      setState(() => _drawn = [..._drawn, _at(details.localPosition, size)]);
    } else if (markup.tool == MarkTool.move && markup.selected != null) {
      setState(() => _dragged += details.delta);
    }
  }

  Future<void> _end(Size size, MarkupState markup) async {
    final (drawn, dragged) = (_drawn, _dragged);
    setState(() {
      _drawn = const [];
      _dragged = Offset.zero;
    });
    final selected = markup.selected;
    if (markup.draws && drawn.isNotEmpty) {
      await _controller.draw(drawn);
    } else if (selected != null && dragged != Offset.zero) {
      await _controller.move(selected, (
        x: dragged.dx / size.width,
        y: dragged.dy / size.height,
      ));
    }
  }

  Marking? _draft(MarkupState markup, Size size) {
    if (_drawn.isNotEmpty) {
      return Marking(
        id: _draftId,
        kind: markup.kind,
        colour: markup.colour,
        width: markup.width,
        points: _drawn,
      );
    }
    final chosen = markup.chosen;
    if (chosen == null || _dragged == Offset.zero) return null;
    final (dx, dy) = (_dragged.dx / size.width, _dragged.dy / size.height);
    final at = chosen.at;
    return Marking(
      id: _draftId,
      kind: chosen.kind,
      colour: chosen.colour,
      width: chosen.width,
      points: [
        for (final point in chosen.points) (x: point.x + dx, y: point.y + dy),
      ],
      at: at == null ? null : (x: at.x + dx, y: at.y + dy),
    );
  }

  @override
  Widget build(BuildContext context) {
    final markup = ref.watch(markupControllerProvider(widget.pageId));
    final tokens = context.brick;
    final gap = tokens.spacing.sm;
    final page = widget.page;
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
        final draft = _draft(markup, size);
        final dragging = draft != null && _drawn.isEmpty;
        return Center(
          child: SizedBox.fromSize(
            size: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Semantics(
                    label: AppLocalizations.of(context).markupPageLabel,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: markup.hidden
                          ? null
                          : (details) =>
                                _tap(details.localPosition, size, markup),
                      onPanStart: markup.hidden
                          ? null
                          : (details) =>
                                _start(details.localPosition, size, markup),
                      onPanUpdate: markup.hidden
                          ? null
                          : (details) => _update(details, size, markup),
                      onPanEnd: markup.hidden
                          ? null
                          : (_) => _end(size, markup),
                      child: Image.memory(
                        page.bytes,
                        fit: BoxFit.fill,
                        gaplessPlayback: true,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
                if (!markup.hidden)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: MarkupPainter(
                          markings: [
                            for (final marking in markup.markings)
                              if (!(dragging && marking.id == markup.selected))
                                marking,
                          ],
                          colours: markup.colours,
                          selected: markup.selected,
                          selectedColour: tokens.colors.primary,
                          pinSize: tokens.spacing.lg,
                          draft: draft,
                        ),
                      ),
                    ),
                  ),
                if (!markup.hidden)
                  for (final marking in markup.markings)
                    MarkingNode(
                      pageId: widget.pageId,
                      marking: marking,
                      pageSize: size,
                      selected: marking.id == markup.selected,
                    ),
              ],
            ),
          ),
        );
      },
    );
  }
}
