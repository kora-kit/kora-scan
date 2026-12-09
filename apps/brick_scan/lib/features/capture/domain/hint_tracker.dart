import 'package:brick_scan/features/capture/domain/outline_tracker.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';

enum CaptureHint { pointAtPage, moveCloser, dark, glare, takeByHand }

final class HintTracker {
  static const settle = 10;
  static const lost = 45;

  int _dark = 0;
  int _glare = 0;
  int _blurred = 0;
  int _missing = 0;

  bool get darkScene => _dark >= settle;

  CaptureHint? feed(PreviewReading reading, OutlineStatus status) {
    _dark = reading.dark ? _dark + 1 : 0;
    _glare = reading.glare ? _glare + 1 : 0;
    _blurred = reading.blurred ? _blurred + 1 : 0;
    _missing = status == OutlineStatus.none ? _missing + 1 : 0;
    return switch (this) {
      _ when _dark >= settle => CaptureHint.dark,
      _ when _glare >= settle => CaptureHint.glare,
      _ when _blurred >= settle && status != OutlineStatus.none =>
        CaptureHint.moveCloser,
      _ when _missing >= lost => CaptureHint.takeByHand,
      _ when _missing >= settle => CaptureHint.pointAtPage,
      _ => null,
    };
  }
}
