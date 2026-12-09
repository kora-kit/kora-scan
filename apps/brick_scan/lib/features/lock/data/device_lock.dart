import 'package:brick_scan/features/lock/domain/app_lock.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesLockStore implements LockStore {
  const new();

  static const _onKey = 'scan.app_lock';
  static const _delayKey = 'scan.app_lock_delay';

  @override
  Future<LockChoice> read() async {
    final preferences = await SharedPreferences.getInstance();
    return (
      on: preferences.getBool(_onKey) ?? false,
      delay:
          LockDelay.values.asNameMap()[preferences.getString(_delayKey)] ??
          LockDelay.atOnce,
    );
  }

  @override
  Future<void> write(LockChoice choice) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onKey, choice.on);
    await preferences.setString(_delayKey, choice.delay.name);
  }
}

class PluginDeviceAuth implements DeviceAuth {
  const new();

  @override
  Future<bool> available() async {
    try {
      return await LocalAuthentication().isDeviceSupported();
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await LocalAuthentication().authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

class ChannelScreenShield implements ScreenShield {
  const new();

  static const _channel = MethodChannel('dev.brick.brick_scan/screen');

  @override
  Future<void> setHidden({required bool hidden}) async {
    try {
      await _channel.invokeMethod<void>('setHidden', hidden);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }
}

class PluginScanShortcut implements ScanShortcut {
  const new();

  static const _type = 'scan';

  @override
  Future<void> offer(String title, void Function() onScan) async {
    try {
      const actions = QuickActions();
      await actions.initialize((type) {
        if (type == _type) onScan();
      });
      await actions.setShortcutItems([
        ShortcutItem(type: _type, localizedTitle: title),
      ]);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }
}
