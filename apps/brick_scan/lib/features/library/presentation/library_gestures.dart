import 'dart:async';

import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/domain/selection_stroke.dart';
import 'package:brick_scan/features/library/presentation/drop_actions.dart';
import 'package:brick_scan/features/library/presentation/drop_zones.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/library_drag.dart';
import 'package:brick_scan/features/library/presentation/library_items.dart';
import 'package:brick_scan/features/library/presentation/library_recognizers.dart';
import 'package:brick_scan/features/library/presentation/selection_documents.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const double _edgeScrollSpeed = 12;

class LibraryGestures extends ConsumerStatefulWidget {
  const new({
    required this.scope,
    required this.grid,
    required this.child,
    super.key,
  });

  final LibraryScope scope;
  final bool grid;
  final Widget child;

  @override
  ConsumerState<LibraryGestures> createState() => _LibraryGesturesState();
}

class _LibraryGesturesState extends ConsumerState<LibraryGestures> {
  final _items = LibraryItems();
  EdgeDraggingAutoScroller? _scroller;
  EdgeDraggingAutoScroller? _stripScroller;
  ({Set<String> base, String from, bool adding})? _stroke;
  String? _reached;
  String? _held;
  bool _wasChosen = false;
  Offset _at = Offset.zero;

  LibrarySelection get _selection =>
      ref.read(librarySelectionProvider.notifier);

  LibraryDrag get _drag => ref.read(libraryDragProvider.notifier);

  void _holdStart(LongPressStartDetails details) {
    final id = _items.cardAt(details.globalPosition);
    if (id == null) return;
    _held = id;
    _wasChosen = ref.read(librarySelectionProvider)?.contains(id) ?? false;
    unawaited(BrickHaptics.selection());
    if (!_wasChosen) _selection.toggle(id);
  }

  void _holdMove(LongPressMoveUpdateDetails details) {
    final id = _held;
    if (id == null) return;
    _at = details.globalPosition;
    if (ref.read(libraryDragProvider) == null) {
      if (details.offsetFromOrigin.distance < kTouchSlop) return;
      final card = _items.card(id);
      if (card == null || !card.mounted) return;
      _scroller = _edgeScroller(Scrollable.of(card));
      _drag.begin(
        selectedDocuments(
          ref,
          ref.read(librarySelectionProvider) ?? {id},
          scope: widget.scope,
        ),
        id,
        _at,
      );
      unawaited(BrickHaptics.impact());
    }
    _track();
  }

  void _strokeStart(Offset at) {
    final id = _items.circleAt(at);
    final card = id == null ? null : _items.card(id);
    if (id == null || card == null || !card.mounted) return;
    final base = ref.read(librarySelectionProvider) ?? const <String>{};
    _stroke = (base: base, from: id, adding: !base.contains(id));
    _scroller = _edgeScroller(Scrollable.of(card));
    _strokeMove(at);
  }

  void _strokeMove(Offset at) {
    _at = at;
    _track();
  }

  void _sweep(({Set<String> base, String from, bool adding}) stroke) {
    final under = widget.grid ? _items.cardAt(_at) : _items.rowAt(_at);
    final reached = under ?? _reached ?? stroke.from;
    if (reached == _reached) return;
    _reached = reached;
    unawaited(BrickHaptics.selection());
    _selection.choose(
      strokeSelection(
        base: stroke.base,
        order: visibleDocumentIds(ref, widget.scope),
        from: stroke.from,
        to: reached,
        adding: stroke.adding,
      ),
    );
  }

  void _strokeEnd() {
    _stroke = null;
    _reached = null;
    _release();
  }

  void _track() {
    if (!mounted) return;
    final stroke = _stroke;
    if (stroke == null) return _hover();
    _sweep(stroke);
    _edgeScroll(_scroller);
  }

  void _hover() {
    final before = ref.read(libraryDragProvider)?.over;
    _drag.move(_at, DropZoneScope.maybeOf(context)?.at(_at));
    final over = ref.read(libraryDragProvider)?.over;
    if (over != null && over != before) unawaited(BrickHaptics.selection());
    final strip = DropZoneScope.maybeOf(context)?.strip;
    if (strip != _stripScroller?.scrollable) {
      _stripScroller?.stopAutoScroll();
      _stripScroller = strip == null ? null : _edgeScroller(strip);
    }
    _edgeScroll(_scroller);
    _edgeScroll(_stripScroller);
  }

  EdgeDraggingAutoScroller _edgeScroller(ScrollableState scrollable) =>
      EdgeDraggingAutoScroller(
        scrollable,
        onScrollViewScrolled: _track,
        velocityScalar: _edgeScrollSpeed,
      );

  void _edgeScroll(EdgeDraggingAutoScroller? scroller) {
    if (scroller == null) return;
    if (boxHolds(scroller.scrollable.context, _at)) {
      scroller.startAutoScrollIfNecessary(
        Rect.fromCircle(center: _at, radius: context.brick.spacing.xxl),
      );
    } else {
      scroller.stopAutoScroll();
    }
  }

  void _release() {
    _scroller?.stopAutoScroll();
    _stripScroller?.stopAutoScroll();
    _scroller = null;
    _stripScroller = null;
    _held = null;
  }

  void _holdEnd(LongPressEndDetails details) {
    final id = _held;
    _release();
    if (id == null) return;
    final dropped = _drag.end();
    if (dropped == null) {
      if (_wasChosen) _selection.toggle(id);
      return;
    }
    if (dropped.over == null) return;
    unawaited(BrickHaptics.impact());
    unawaited(completeDrop(context, ref, dropped));
  }

  void _holdCancel() {
    _release();
    _drag.end();
  }

  @override
  void dispose() {
    _scroller?.stopAutoScroll();
    _stripScroller?.stopAutoScroll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LibraryItemScope(
    items: _items,
    child: RawGestureDetector(
      excludeFromSemantics: true,
      gestures: {
        CardHoldRecognizer:
            GestureRecognizerFactoryWithHandlers<CardHoldRecognizer>(
              () => CardHoldRecognizer(
                (at) =>
                    _items.cardAt(at) != null && _items.circleAt(at) == null,
              ),
              (hold) => hold
                ..onLongPressStart = _holdStart
                ..onLongPressMoveUpdate = _holdMove
                ..onLongPressEnd = _holdEnd
                ..onLongPressCancel = _holdCancel,
            ),
        StrokeRecognizer:
            GestureRecognizerFactoryWithHandlers<StrokeRecognizer>(
              () => StrokeRecognizer((at) => _items.circleAt(at) != null),
              (stroke) => stroke
                ..onStart = _strokeStart
                ..onMove = _strokeMove
                ..onEnd = _strokeEnd,
            ),
      },
      child: widget.child,
    ),
  );
}
