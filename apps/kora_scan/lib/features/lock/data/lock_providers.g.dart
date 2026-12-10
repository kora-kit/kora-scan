// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lock_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(lockStore)
final lockStoreProvider = LockStoreProvider._();

final class LockStoreProvider
    extends $FunctionalProvider<LockStore, LockStore, LockStore>
    with $Provider<LockStore> {
  LockStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lockStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lockStoreHash();

  @$internal
  @override
  $ProviderElement<LockStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LockStore create(Ref ref) {
    return lockStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LockStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LockStore>(value),
    );
  }
}

String _$lockStoreHash() => r'1a341189db2fc2b15ce8af3c019dc75819e10309';

@ProviderFor(deviceAuth)
final deviceAuthProvider = DeviceAuthProvider._();

final class DeviceAuthProvider
    extends $FunctionalProvider<DeviceAuth, DeviceAuth, DeviceAuth>
    with $Provider<DeviceAuth> {
  DeviceAuthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceAuthProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceAuthHash();

  @$internal
  @override
  $ProviderElement<DeviceAuth> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceAuth create(Ref ref) {
    return deviceAuth(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceAuth value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceAuth>(value),
    );
  }
}

String _$deviceAuthHash() => r'6b592183c84dd25e86242793eab3e2f4803b7c48';

@ProviderFor(screenShield)
final screenShieldProvider = ScreenShieldProvider._();

final class ScreenShieldProvider
    extends $FunctionalProvider<ScreenShield, ScreenShield, ScreenShield>
    with $Provider<ScreenShield> {
  ScreenShieldProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'screenShieldProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$screenShieldHash();

  @$internal
  @override
  $ProviderElement<ScreenShield> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScreenShield create(Ref ref) {
    return screenShield(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScreenShield value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScreenShield>(value),
    );
  }
}

String _$screenShieldHash() => r'59cafee7cd6b7bca1dea5310af448d13fd156632';

@ProviderFor(scanShortcut)
final scanShortcutProvider = ScanShortcutProvider._();

final class ScanShortcutProvider
    extends $FunctionalProvider<ScanShortcut, ScanShortcut, ScanShortcut>
    with $Provider<ScanShortcut> {
  ScanShortcutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scanShortcutProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scanShortcutHash();

  @$internal
  @override
  $ProviderElement<ScanShortcut> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScanShortcut create(Ref ref) {
    return scanShortcut(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScanShortcut value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScanShortcut>(value),
    );
  }
}

String _$scanShortcutHash() => r'd4099246fbe246b927d22e223adcc03947c78b6b';
