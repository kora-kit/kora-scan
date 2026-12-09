import 'dart:math' as math;

import 'package:brick_scan/features/redact/domain/redact_box.dart';
import 'package:brick_scan/features/redact/presentation/redact_box_view.dart';
import 'package:brick_scan/features/redact/presentation/redact_controller.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RedactCanvas extends ConsumerStatefulWidget {
  const new({
    required this.documentId,
    required this.pageId,
    required this.page,
    super.key,
  });

  final String documentId;
  final String pageId;
  final SignPage page;

  @override
  ConsumerState<RedactCanvas> createState() => _RedactCanvasState();
}

class _RedactCanvasState extends ConsumerState<RedactCanvas> {
  Offset? _from;
  Offset? _to;

  RedactBox? _draft(Size size) {
    final (from, to) = (_from, _to);
    if (from == null || to == null) return null;
    return RedactBox.between(
      pageId: widget.pageId,
      fromX: from.dx / size.width,
      fromY: from.dy / size.height,
      toX: to.dx / size.width,
      toY: to.dy / size.height,
    );
  }

  void _finish(Size size) {
    final draft = _draft(size);
    setState(() => _from = _to = null);
    if (draft == null) return;
    ref.read(redactControllerProvider(widget.documentId).notifier).add(draft);
  }

  @override
  Widget build(BuildContext context) {
    final provider = redactControllerProvider(widget.documentId);
    final redact = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final tokens = context.brick;
    final gap = tokens.spacing.minTapTarget;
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
        final draft = _draft(size);
        return Center(
          child: SizedBox.fromSize(
            size: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Semantics(
                    label: AppLocalizations.of(context).redactPageLabel,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => controller.select(null),
                      onPanDown: (details) =>
                          setState(() => _from = details.localPosition),
                      onPanCancel: () => setState(() => _from = _to = null),
                      onPanUpdate: (details) =>
                          setState(() => _to = details.localPosition),
                      onPanEnd: (_) => _finish(size),
                      child: Image.memory(
                        page.bytes,
                        fit: BoxFit.fill,
                        gaplessPlayback: true,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
                for (final (index, box) in redact.boxes.indexed)
                  if (box.pageId == widget.pageId)
                    Positioned(
                      left: box.x * size.width,
                      top: box.y * size.height,
                      width: box.width * size.width,
                      height: box.height * size.height,
                      child: RedactBoxView(
                        selected: redact.selected == index,
                        pageSize: size,
                        onSelect: () => controller.select(index),
                        onMove: (dx, dy) => controller.move(index, dx, dy),
                        onResize: (dw, dh) => controller.resize(index, dw, dh),
                      ),
                    ),
                if (draft != null)
                  Positioned(
                    left: draft.x * size.width,
                    top: draft.y * size.height,
                    width: draft.width * size.width,
                    height: draft.height * size.height,
                    child: IgnorePointer(
                      child: ColoredBox(color: tokens.colors.scrim),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
