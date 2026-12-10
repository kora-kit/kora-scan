enum LockDelay {
  atOnce(Duration.zero),
  oneMinute(Duration(minutes: 1)),
  fiveMinutes(Duration(minutes: 5));

  new(this.wait);

  final Duration wait;
}

typedef LockChoice = ({bool on, LockDelay delay});

abstract interface class LockStore {
  Future<LockChoice> read();

  Future<void> write(LockChoice choice);
}

abstract interface class DeviceAuth {
  Future<bool> available();

  Future<bool> authenticate(String reason);
}

abstract interface class ScreenShield {
  Future<void> setHidden({required bool hidden});
}

abstract interface class ScanShortcut {
  Future<void> offer(String title, void Function() onScan);
}
