import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/domain/hint_tracker.dart';
import 'package:brick_scan/features/capture/domain/outline_tracker.dart';
import 'package:brick_scan/features/capture/domain/page_glimpse.dart';
import 'package:brick_scan/features/capture/domain/preview_frame.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'live_outline.g.dart';

final class LiveView {
  const new({this.outline = const OutlineView(), this.hint});

  final OutlineView outline;
  final CaptureHint? hint;

  OutlineStatus get status => outline.status;
}

@riverpod
class LiveOutline extends _$LiveOutline {
  late final _tracker = OutlineTracker(ref.read(captureClockProvider));
  final _hints = HintTracker();
  bool _busy = false;

  @override
  LiveView build() {
    final subscription = ref.watch(pageCameraProvider).frames().listen(_read);
    ref.onDispose(subscription.cancel);
    return const LiveView();
  }

  void pageTaken() =>
      state = LiveView(outline: _tracker.taken(), hint: state.hint);

  void _read(PreviewFrame frame) {
    if (_busy) return;
    _busy = true;
    unawaited(_detect(frame));
  }

  Future<void> _detect(PreviewFrame frame) async {
    final read = await ref.read(captureRepositoryProvider).readPreview(frame);
    _busy = false;
    if (!ref.mounted) return;
    final reading = switch (read) {
      Ok(:final value) => value,
      Err() => const PreviewReading(),
    };
    final view = _tracker.feed(
      reading.outline,
      look: (corners) => PageGlimpse.of(frame, corners),
    );
    final hint = _hints.feed(reading, view.status);
    final last = state.outline;
    if (view.status != last.status ||
        view.corners != last.corners ||
        view.steadiness != last.steadiness ||
        view.fresh != last.fresh ||
        hint != state.hint) {
      state = LiveView(outline: view, hint: hint);
    }
  }
}
