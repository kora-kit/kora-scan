// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unlock_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(lifetimeUnlockStore)
final lifetimeUnlockStoreProvider = LifetimeUnlockStoreProvider._();

final class LifetimeUnlockStoreProvider
    extends
        $FunctionalProvider<
          LifetimeUnlockStore,
          LifetimeUnlockStore,
          LifetimeUnlockStore
        >
    with $Provider<LifetimeUnlockStore> {
  LifetimeUnlockStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lifetimeUnlockStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lifetimeUnlockStoreHash();

  @$internal
  @override
  $ProviderElement<LifetimeUnlockStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LifetimeUnlockStore create(Ref ref) {
    return lifetimeUnlockStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LifetimeUnlockStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LifetimeUnlockStore>(value),
    );
  }
}

String _$lifetimeUnlockStoreHash() =>
    r'7610b1a0fc35d281a3c09c9385e5767edec8929c';
