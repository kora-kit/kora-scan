// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'combine_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(combineRepository)
final combineRepositoryProvider = CombineRepositoryProvider._();

final class CombineRepositoryProvider
    extends
        $FunctionalProvider<
          CombineRepository,
          CombineRepository,
          CombineRepository
        >
    with $Provider<CombineRepository> {
  CombineRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'combineRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$combineRepositoryHash();

  @$internal
  @override
  $ProviderElement<CombineRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CombineRepository create(Ref ref) {
    return combineRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CombineRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CombineRepository>(value),
    );
  }
}

String _$combineRepositoryHash() => r'c8be166507842c9dc1aa5bc19ca64037cb227dc2';
