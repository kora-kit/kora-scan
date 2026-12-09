import 'package:brick_scan/features/lock/domain/app_lock.dart';

class MemoryLockStore implements LockStore {
  new([this.choice = (on: false, delay: LockDelay.atOnce)]);

  LockChoice choice;

  @override
  Future<LockChoice> read() async => choice;

  @override
  Future<void> write(LockChoice choice) async => this.choice = choice;
}

class MemoryDeviceAuth implements DeviceAuth {
  new({this.set = true, this.accepts = true});

  bool set;
  bool accepts;
  final List<String> asked = [];

  @override
  Future<bool> available() async => set;

  @override
  Future<bool> authenticate(String reason) async {
    asked.add(reason);
    return set && accepts;
  }
}

class MemoryScreenShield implements ScreenShield {
  bool hidden = false;

  @override
  Future<void> setHidden({required bool hidden}) async => this.hidden = hidden;
}

class MemoryScanShortcut implements ScanShortcut {
  String? title;
  void Function()? onScan;

  @override
  Future<void> offer(String title, void Function() onScan) async {
    this.title = title;
    this.onScan = onScan;
  }
}
