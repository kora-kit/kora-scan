import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class CardHoldRecognizer extends LongPressGestureRecognizer {
  new(this._onCard);

  final bool Function(Offset global) _onCard;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _onCard(event.position) && super.isPointerAllowed(event);
}

class StrokeRecognizer extends OneSequenceGestureRecognizer {
  new(this._onCircle);

  final bool Function(Offset global) _onCircle;
  ValueChanged<Offset>? onStart;
  ValueChanged<Offset>? onMove;
  VoidCallback? onEnd;
  int? _pointer;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _pointer == null &&
      _onCircle(event.position) &&
      super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _pointer = event.pointer;
    resolve(GestureDisposition.accepted);
    onStart?.call(event.position);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      onMove?.call(event.position);
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      stopTrackingPointer(event.pointer);
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _pointer = null;
    onEnd?.call();
  }

  @override
  String get debugDescription => 'selection stroke';
}
