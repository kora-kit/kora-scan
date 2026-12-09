import 'dart:math' as math;

import 'package:brick_scan/features/editing/presentation/look_adjust_slider.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_bar.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_controller.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_panel.dart';
import 'package:brick_scan/features/editing/presentation/look_page_view.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

enum _Part { page, bar, panel }

class LookEditorBody extends StatefulWidget {
  const new({
    required this.editor,
    required this.controller,
    required this.saving,
    required this.onClose,
    required this.onDone,
    super.key,
  });

  final LookEditorState editor;
  final LookEditorController controller;
  final bool saving;
  final VoidCallback onClose;
  final VoidCallback onDone;

  @override
  State<LookEditorBody> createState() => _LookEditorBodyState();
}

class _LookEditorBodyState extends State<LookEditorBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _focus = AnimationController(vsync: this);
  LookSlider? _held;
  bool _dragging = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _focus.duration = still ? Duration.zero : context.brick.motion.fast;
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _hold(LookSlider slider) {
    if (_dragging && _held == slider) return;
    setState(() {
      _held = slider;
      _dragging = true;
    });
    _focus.forward();
  }

  void _release() {
    if (!_dragging) return;
    setState(() => _dragging = false);
    _focus.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final chrome = ReverseAnimation(_focus);
    return CustomMultiChildLayout(
      delegate: _EditorLayout(
        focus: _focus,
        curve: tokens.motion.curve,
        minPage: tokens.spacing.gridTile,
      ),
      children: [
        LayoutId(
          id: _Part.page,
          child: LookPageView(editor: widget.editor),
        ),
        LayoutId(
          id: _Part.bar,
          child: LookChrome(
            chrome: chrome,
            hidden: _dragging,
            child: LookEditorBar(
              editor: widget.editor,
              saving: widget.saving,
              onClose: widget.onClose,
              onDone: widget.onDone,
            ),
          ),
        ),
        LayoutId(
          id: _Part.panel,
          child: LookEditorPanel(
            editor: widget.editor,
            controller: widget.controller,
            chrome: chrome,
            held: _held,
            dragging: _dragging,
            locked: widget.saving,
            onHold: _hold,
            onRelease: _release,
          ),
        ),
      ],
    );
  }
}

class _EditorLayout extends MultiChildLayoutDelegate {
  new({required this.focus, required this.curve, required this.minPage})
    : super(relayout: focus);

  final Animation<double> focus;
  final Curve curve;
  final double minPage;

  @override
  void performLayout(Size size) {
    final wide = BoxConstraints.tightFor(width: size.width);
    final bar = layoutChild(_Part.bar, wide.copyWith(maxHeight: size.height));
    final page = math.max(minPage, size.height / 3);
    final room = (size.height - bar.height - page).clamp(0.0, size.height);
    final panel = layoutChild(_Part.panel, wide.copyWith(maxHeight: room));
    positionChild(_Part.bar, Offset.zero);
    positionChild(_Part.panel, Offset(0, size.height - panel.height));
    final resting = Rect.fromLTRB(
      0,
      bar.height,
      size.width,
      (size.height - panel.height).clamp(bar.height, size.height),
    );
    final shown = Rect.lerp(
      resting,
      Offset.zero & size,
      curve.transform(focus.value),
    )!;
    layoutChild(_Part.page, BoxConstraints.tight(shown.size));
    positionChild(_Part.page, shown.topLeft);
  }

  @override
  bool shouldRelayout(_EditorLayout oldDelegate) =>
      oldDelegate.minPage != minPage ||
      oldDelegate.focus != focus ||
      oldDelegate.curve != curve;
}
