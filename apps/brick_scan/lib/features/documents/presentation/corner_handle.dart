import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class CornerHandle extends StatefulWidget {
  const new({
    required this.corner,
    required this.center,
    required this.position,
    required this.imageSize,
    required this.selected,
    required this.onTap,
    required this.onDragStart,
    required this.onDrag,
    required this.onDragEnd,
    required this.onNudge,
    super.key,
  });

  final Corner corner;
  final Offset center;
  final Offset position;
  final Size imageSize;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDragStart;
  final ValueChanged<Offset> onDrag;
  final VoidCallback onDragEnd;
  final void Function(Offset direction, CornerStep step) onNudge;

  @override
  State<CornerHandle> createState() => _CornerHandleState();
}

class _CornerHandleState extends State<CornerHandle> {
  bool _focused = false;

  static final Map<LogicalKeyboardKey, Offset> _arrows = {
    LogicalKeyboardKey.arrowLeft: const Offset(-1, 0),
    LogicalKeyboardKey.arrowRight: const Offset(1, 0),
    LogicalKeyboardKey.arrowUp: const Offset(0, -1),
    LogicalKeyboardKey.arrowDown: const Offset(0, 1),
  };

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final direction = _arrows[event.logicalKey];
    if (direction == null || event is KeyUpEvent) return KeyEventResult.ignored;
    final large = HardwareKeyboard.instance.isShiftPressed;
    widget.onNudge(direction, large ? CornerStep.large : CornerStep.small);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final target = tokens.spacing.minTapTarget;
    final dot = _focused || widget.selected
        ? tokens.spacing.lg
        : tokens.spacing.md;
    return Positioned(
      left: widget.center.dx - target / 2,
      top: widget.center.dy - target / 2,
      width: target,
      height: target,
      child: FocusTraversalOrder(
        order: NumericFocusOrder(widget.corner.index.toDouble()),
        child: Focus(
          onKeyEvent: _onKey,
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: _CornerSemantics(
            widget: widget,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onTap,
              onPanStart: (_) => widget.onDragStart(),
              onPanUpdate: (details) => widget.onDrag(details.delta),
              onPanEnd: (_) => widget.onDragEnd(),
              onPanCancel: widget.onDragEnd,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.colors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.selected
                          ? tokens.colors.warning
                          : tokens.colors.onPrimary,
                      width: widget.selected
                          ? tokens.spacing.xs
                          : tokens.spacing.xxs,
                    ),
                  ),
                  child: SizedBox.square(dimension: dot),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerSemantics extends StatelessWidget {
  const new({required this.widget, required this.child});

  final CornerHandle widget;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final position = widget.position;
    final size = widget.imageSize;
    void nudge(Offset direction, CornerStep step) =>
        widget.onNudge(direction, step);
    final moves = {
      l10n.cornerMoveLeft: () => nudge(const Offset(-1, 0), CornerStep.small),
      l10n.cornerMoveRight: () => nudge(const Offset(1, 0), CornerStep.small),
      l10n.cornerMoveUp: () => nudge(const Offset(0, -1), CornerStep.small),
      l10n.cornerMoveDown: () => nudge(const Offset(0, 1), CornerStep.small),
      l10n.cornerMoveFarLeft: () =>
          nudge(const Offset(-1, 0), CornerStep.large),
      l10n.cornerMoveFarRight: () =>
          nudge(const Offset(1, 0), CornerStep.large),
      l10n.cornerMoveFarUp: () => nudge(const Offset(0, -1), CornerStep.large),
      l10n.cornerMoveFarDown: () => nudge(const Offset(0, 1), CornerStep.large),
    };
    return Semantics(
      sortKey: OrdinalSortKey(widget.corner.index.toDouble()),
      selected: widget.selected,
      onTap: widget.onTap,
      label: switch (widget.corner) {
        Corner.topLeft => l10n.cornerTopLeft,
        Corner.topRight => l10n.cornerTopRight,
        Corner.bottomRight => l10n.cornerBottomRight,
        Corner.bottomLeft => l10n.cornerBottomLeft,
      },
      value: l10n.cornerPosition(
        (position.dx / size.width * 100).round(),
        (position.dy / size.height * 100).round(),
      ),
      customSemanticsActions: {
        for (final MapEntry(:key, :value) in moves.entries)
          CustomSemanticsAction(label: key): value,
      },
      child: child,
    );
  }
}
