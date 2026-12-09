import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/documents/domain/card_layout.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesCaptureSettingsStore implements CaptureSettingsStore {
  const new();

  static const _auto = 'scan.auto_capture';
  static const _legacyMode = 'scan.capture_mode';
  static const _session = 'scan.capture_session';
  static const _guide = 'scan.capture_guide';
  static const _light = 'scan.capture_light';
  static const _grid = 'scan.capture_grid';
  static const _look = 'scan.capture_look';
  static const _importEdges = 'scan.capture_import_edges';
  static const _rightFirst = 'scan.capture_right_first';
  static const _introduced = 'scan.capture_introduced';
  static const _cardLayout = 'scan.capture_card_layout';

  @override
  Future<CaptureSettings> read() async {
    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString(_legacyMode);
    const defaults = CaptureSettings();
    return CaptureSettings(
      autoCapture: prefs.getBool(_auto) ?? defaults.autoCapture,
      session:
          SessionMode.values.asNameMap()[prefs.getString(_session)] ??
          (legacy == 'documentPerCapture'
              ? SessionMode.perCapture
              : defaults.session),
      guide:
          CaptureGuide.values.asNameMap()[prefs.getString(_guide)] ??
          (legacy == 'idCard' ? CaptureGuide.idCard : defaults.guide),
      light:
          LightMode.values.asNameMap()[prefs.getString(_light)] ??
          defaults.light,
      grid: prefs.getBool(_grid) ?? defaults.grid,
      look:
          PageLook.values.asNameMap()[prefs.getString(_look)] ?? defaults.look,
      findImportEdges: prefs.getBool(_importEdges) ?? defaults.findImportEdges,
      rightPageFirst: prefs.getBool(_rightFirst),
      introduced: prefs.getBool(_introduced) ?? defaults.introduced,
      cardLayout:
          CardLayout.values.asNameMap()[prefs.getString(_cardLayout)] ??
          defaults.cardLayout,
    );
  }

  @override
  Future<void> write(CaptureSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_auto, settings.autoCapture);
    await prefs.setString(_session, settings.session.name);
    await prefs.setString(_guide, settings.guide.name);
    await prefs.setString(_light, settings.light.name);
    await prefs.setBool(_grid, settings.grid);
    await prefs.setString(_look, settings.look.name);
    await prefs.setBool(_importEdges, settings.findImportEdges);
    await prefs.setBool(_introduced, settings.introduced);
    await prefs.setString(_cardLayout, settings.cardLayout.name);
    final rightFirst = settings.rightPageFirst;
    if (rightFirst == null) {
      await prefs.remove(_rightFirst);
    } else {
      await prefs.setBool(_rightFirst, rightFirst);
    }
    await prefs.remove(_legacyMode);
  }
}

class MemoryCaptureSettingsStore implements CaptureSettingsStore {
  new([this.settings = const CaptureSettings()]);

  CaptureSettings settings;

  @override
  Future<CaptureSettings> read() async => settings;

  @override
  Future<void> write(CaptureSettings settings) async =>
      this.settings = settings;
}

class PreferencesCameraIntroStore implements CameraIntroStore {
  const new();

  static const _key = 'scan.camera_explained';

  @override
  Future<bool> wasExplained() async =>
      (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  @override
  Future<void> markExplained() async {
    await (await SharedPreferences.getInstance()).setBool(_key, true);
  }
}
