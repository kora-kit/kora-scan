// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'engine_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(databaseKeyStore)
final databaseKeyStoreProvider = DatabaseKeyStoreProvider._();

final class DatabaseKeyStoreProvider
    extends
        $FunctionalProvider<
          DatabaseKeyStore,
          DatabaseKeyStore,
          DatabaseKeyStore
        >
    with $Provider<DatabaseKeyStore> {
  DatabaseKeyStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'databaseKeyStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$databaseKeyStoreHash();

  @$internal
  @override
  $ProviderElement<DatabaseKeyStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DatabaseKeyStore create(Ref ref) {
    return databaseKeyStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DatabaseKeyStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DatabaseKeyStore>(value),
    );
  }
}

String _$databaseKeyStoreHash() => r'7d62ddbdc115ff99c4bb2700acd9ef793b48ccea';

@ProviderFor(scanEngine)
final scanEngineProvider = ScanEngineProvider._();

final class ScanEngineProvider
    extends
        $FunctionalProvider<
          AsyncValue<ScanEngine>,
          ScanEngine,
          FutureOr<ScanEngine>
        >
    with $FutureModifier<ScanEngine>, $FutureProvider<ScanEngine> {
  ScanEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scanEngineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scanEngineHash();

  @$internal
  @override
  $FutureProviderElement<ScanEngine> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<ScanEngine> create(Ref ref) {
    return scanEngine(ref);
  }
}

String _$scanEngineHash() => r'cc25aa66a3ceb511020bfd61b12eb7d66c4b7b81';
