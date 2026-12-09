// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flatten_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(flattenRepository)
final flattenRepositoryProvider = FlattenRepositoryProvider._();

final class FlattenRepositoryProvider
    extends
        $FunctionalProvider<
          FlattenRepository,
          FlattenRepository,
          FlattenRepository
        >
    with $Provider<FlattenRepository> {
  FlattenRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'flattenRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$flattenRepositoryHash();

  @$internal
  @override
  $ProviderElement<FlattenRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FlattenRepository create(Ref ref) {
    return flattenRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FlattenRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FlattenRepository>(value),
    );
  }
}

String _$flattenRepositoryHash() => r'dbdbd99b86450579d62a71f87f9e301f2f7a0dbc';
