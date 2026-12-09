import 'package:brick_scan/features/capture/domain/capture_mode.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesCaptureModeStore implements CaptureModeStore {
  const new();

  static const _key = 'scan.capture_mode';

  @override
  Future<CaptureMode> read() async {
    final name = (await SharedPreferences.getInstance()).getString(_key);
    return CaptureMode.values.asNameMap()[name] ?? CaptureMode.oneDocument;
  }

  @override
  Future<void> write(CaptureMode mode) async {
    await (await SharedPreferences.getInstance()).setString(_key, mode.name);
  }
}

class MemoryCaptureModeStore implements CaptureModeStore {
  new([this.mode = CaptureMode.oneDocument]);

  CaptureMode mode;

  @override
  Future<CaptureMode> read() async => mode;

  @override
  Future<void> write(CaptureMode mode) async => this.mode = mode;
}

class PreferencesAutoCaptureStore implements AutoCaptureStore {
  const new();

  static const _key = 'scan.auto_capture';

  @override
  Future<bool> read() async =>
      (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  @override
  Future<void> write({required bool on}) async {
    await (await SharedPreferences.getInstance()).setBool(_key, on);
  }
}

class MemoryAutoCaptureStore implements AutoCaptureStore {
  new({this.on = false});

  bool on;

  @override
  Future<bool> read() async => on;

  @override
  Future<void> write({required bool on}) async => this.on = on;
}
