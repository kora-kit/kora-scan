// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'erase_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(eraseRepository)
final eraseRepositoryProvider = EraseRepositoryProvider._();

final class EraseRepositoryProvider
    extends
        $FunctionalProvider<EraseRepository, EraseRepository, EraseRepository>
    with $Provider<EraseRepository> {
  EraseRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eraseRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eraseRepositoryHash();

  @$internal
  @override
  $ProviderElement<EraseRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  EraseRepository create(Ref ref) {
    return eraseRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EraseRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EraseRepository>(value),
    );
  }
}

String _$eraseRepositoryHash() => r'b7c32e145616f3c3e6e1acc0f247d5dd9319a227';
