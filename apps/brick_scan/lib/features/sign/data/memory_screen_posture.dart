import 'package:brick_scan/features/sign/domain/screen_posture.dart';

class MemoryScreenPosture implements ScreenPosture {
  final calls = <String>[];

  bool get lyingDown => calls.isNotEmpty && calls.last == 'lieDown';

  @override
  Future<void> lieDown() async => calls.add('lieDown');

  @override
  Future<void> standUp() async => calls.add('standUp');
}
