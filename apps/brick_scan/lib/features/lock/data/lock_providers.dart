import 'package:brick_scan/features/lock/data/device_lock.dart';
import 'package:brick_scan/features/lock/domain/app_lock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'lock_providers.g.dart';

@Riverpod(keepAlive: true)
LockStore lockStore(Ref ref) => const PreferencesLockStore();

@Riverpod(keepAlive: true)
DeviceAuth deviceAuth(Ref ref) => const PluginDeviceAuth();

@Riverpod(keepAlive: true)
ScreenShield screenShield(Ref ref) => const ChannelScreenShield();

@Riverpod(keepAlive: true)
ScanShortcut scanShortcut(Ref ref) => const PluginScanShortcut();
