import 'package:brick_scan/features/sign/domain/screen_posture.dart';
import 'package:flutter/services.dart';

class SystemScreenPosture implements ScreenPosture {
  const new({this.usual = const [], this.usualBars = SystemUiMode.edgeToEdge});

  final List<DeviceOrientation> usual;
  final SystemUiMode usualBars;

  @override
  Future<void> lieDown() async {
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  Future<void> standUp() async {
    await SystemChrome.setPreferredOrientations(usual);
    await SystemChrome.setEnabledSystemUIMode(usualBars);
  }
}
