import 'dart:ui';

import 'package:brick_scan/features/documents/domain/page_corners.dart';

enum OutlineStatus { none, found, steady }

final class OutlineView {
  const new({
    this.status = OutlineStatus.none,
    this.corners,
    this.steadiness = 0,
  });

  final OutlineStatus status;
  final PageCorners? corners;
  final double steadiness;
}

final class OutlineTracker {
  static const showAfter = 3;
  static const steadyAfter = 8;
  static const hideAfter = 4;
  static const samePage = 0.05;
  static const still = 0.015;
  static const follow = 0.5;

  PageCorners? _last;
  PageCorners? _shown;
  int _seen = 0;
  int _still = 0;
  int _missed = 0;
  OutlineView _view = const OutlineView();

  OutlineView get view => _view;

  OutlineView feed(PageCorners? found) {
    final last = _last;
    if (found == null) {
      _missed++;
      if (_missed >= hideAfter) _reset();
      return _view;
    }
    _missed = 0;
    final shown = _shown;
    if (last != null && shown != null && _distance(last, found) <= samePage) {
      _seen++;
      _still = _distance(last, found) <= still ? _still + 1 : 0;
      _shown = _towards(shown, found);
    } else {
      _seen = 1;
      _still = 0;
      _shown = found;
    }
    _last = found;
    final corners = _shown;
    return _view = switch (_seen) {
      < showAfter =>
        _view.status == OutlineStatus.none
            ? _view
            : OutlineView(status: OutlineStatus.found, corners: corners),
      _ when _still >= steadyAfter => OutlineView(
        status: OutlineStatus.steady,
        corners: corners,
        steadiness: 1,
      ),
      _ => OutlineView(
        status: OutlineStatus.found,
        corners: corners,
        steadiness: _still / steadyAfter,
      ),
    };
  }

  void _reset() {
    _last = null;
    _shown = null;
    _seen = 0;
    _still = 0;
    _view = const OutlineView();
  }

  static PageCorners _towards(PageCorners from, PageCorners to) {
    Offset part(Corner corner) =>
        Offset.lerp(from[corner], to[corner], follow) ?? to[corner];
    return PageCorners(
      topLeft: part(Corner.topLeft),
      topRight: part(Corner.topRight),
      bottomRight: part(Corner.bottomRight),
      bottomLeft: part(Corner.bottomLeft),
    );
  }

  static double _distance(PageCorners a, PageCorners b) =>
      [for (final corner in Corner.values) (a[corner] - b[corner]).distance]
          .reduce((x, y) => x > y ? x : y);
}
