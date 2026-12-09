import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/session_look.dart';
import 'package:brick_scan/features/documents/domain/card_layout.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'capture_settings_controller.g.dart';

@Riverpod(keepAlive: true)
class CaptureSettingsController extends _$CaptureSettingsController {
  @override
  Future<CaptureSettings> build() =>
      ref.watch(captureSettingsStoreProvider).read();

  CaptureSettings get current => state.value ?? const CaptureSettings();

  Future<void> _save(CaptureSettings next) async {
    state = AsyncData(next);
    await ref.read(captureSettingsStoreProvider).write(next);
  }

  Future<void> setAutoCapture({required bool on}) =>
      _save(current.copyWith(autoCapture: on));

  Future<void> setSession(SessionMode session) =>
      _save(current.copyWith(session: session));

  Future<void> setGuide(CaptureGuide guide) =>
      _save(current.copyWith(guide: guide));

  Future<void> setLight(LightMode light) =>
      _save(current.copyWith(light: light));

  Future<void> cycleLight() => setLight(current.light.next);

  Future<void> setGrid({required bool on}) => _save(current.copyWith(grid: on));

  Future<void> setLook(PageLook look) {
    ref.read(sessionLookProvider.notifier).look = null;
    return _save(current.copyWith(look: look));
  }

  PageLook get lookForNewPages => ref.read(sessionLookProvider) ?? current.look;

  Future<void> setFindImportEdges({required bool on}) =>
      _save(current.copyWith(findImportEdges: on));

  Future<void> setRightPageFirst({required bool on}) =>
      _save(current.copyWith(rightPageFirst: on));

  Future<void> setCardLayout(CardLayout layout) =>
      _save(current.copyWith(cardLayout: layout));

  Future<void> markIntroduced() => _save(current.copyWith(introduced: true));
}
