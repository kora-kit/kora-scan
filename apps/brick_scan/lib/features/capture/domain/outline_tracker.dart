import 'dart:ui';

import 'package:brick_scan/features/capture/domain/page_glimpse.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';

enum OutlineStatus { none, found, steady }

final class OutlineView {
  const new({
    this.status = OutlineStatus.none,
    this.corners,
    this.steadiness = 0,
    this.fresh = true,
  });

  final OutlineStatus status;
  final PageCorners? corners;
  final double steadiness;
  final bool fresh;

  bool get settling => steadiness >= OutlineTracker.settling;
}

final class OutlineTracker {
  new(this._clock);

  static const showAfter = Duration(milliseconds: 150);
  static const steadyAfter = Duration(milliseconds: 800);
  static const keepFor = Duration(milliseconds: 500);
  static const freshAfter = Duration(seconds: 1);
  static const settleAfter = Duration(milliseconds: 700);
  static const samePage = 0.08;
  static const still = 0.035;
  static const otherPage = 0.12;
  static const follow = 0.5;
  static const settling = 0.25;

  final DateTime Function() _clock;
  PageCorners? _last;
  PageCorners? _shown;
  PageCorners? _anchor;
  PageCorners? _taken;
  DateTime? _since;
  DateTime? _stillSince;
  DateTime? _seenAt;
  DateTime? _takenAt;
  PageGlimpse? _lastLook;
  PageGlimpse? _takenLook;
  bool _visible = false;
  bool _fresh = true;
  OutlineView _view = const OutlineView();

  OutlineView get view => _view;

  OutlineView feed(
    PageCorners? found, {
    PageGlimpse? Function(PageCorners corners)? look,
  }) {
    final now = _clock();
    final seenAt = _seenAt;
    final watched = _watch(now, look);
    if (seenAt != null) {
      final gap = now.difference(seenAt);
      if (gap >= freshAfter && !watched) _renew();
      if (gap > keepFor) _lose();
    }
    if (found != null) _lastLook = look?.call(found);
    if (found == null) return _view = _repeated();
    final last = _last;
    final shown = _shown;
    if (last != null && shown != null && _distance(last, found) <= samePage) {
      _shown = _towards(shown, found);
    } else {
      _since = now;
      _shown = found;
      _anchor = null;
    }
    final anchor = _anchor;
    if (anchor == null || _distance(anchor, found) > still) {
      _anchor = found;
      _stillSince = now;
    }
    _last = found;
    _seenAt = now;
    final taken = _taken;
    if (taken != null && _distance(taken, found) > otherPage) _renew();
    return _view = _measured(now, found);
  }

  bool _watch(DateTime now, PageGlimpse? Function(PageCorners corners)? look) {
    final taken = _taken;
    final seen = taken == null ? null : look?.call(taken);
    if (seen == null) return false;
    final before = _takenLook;
    final takenAt = _takenAt ?? now;
    if (before == null || now.difference(takenAt) < settleAfter) {
      _takenLook = seen;
    } else if (seen.differsFrom(before)) {
      _renew();
    }
    return true;
  }

  OutlineView taken() {
    _taken = _last;
    _takenAt = _clock();
    _takenLook = _lastLook;
    _fresh = _last == null;
    return _view = _repeated();
  }

  OutlineView _measured(DateTime now, PageCorners found) {
    final since = _since ?? now;
    _visible = _visible || now.difference(since) >= showAfter;
    if (!_visible) return OutlineView(fresh: _fresh);
    final held = now.difference(_stillSince ?? now);
    final steadiness = (held.inMicroseconds / steadyAfter.inMicroseconds)
        .clamp(0, 1)
        .toDouble();
    return OutlineView(
      status: steadiness >= 1 ? OutlineStatus.steady : OutlineStatus.found,
      corners: _shown ?? found,
      steadiness: steadiness,
      fresh: _fresh,
    );
  }

  OutlineView _repeated() => _visible
      ? OutlineView(
          status: _view.status,
          corners: _view.corners,
          steadiness: _view.steadiness,
          fresh: _fresh,
        )
      : OutlineView(fresh: _fresh);

  void _renew() {
    _fresh = true;
    _taken = null;
    _takenLook = null;
  }

  void _lose() {
    _last = null;
    _lastLook = null;
    _shown = null;
    _anchor = null;
    _since = null;
    _stillSince = null;
    _visible = false;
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
