// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'markup_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(markupRepository)
final markupRepositoryProvider = MarkupRepositoryProvider._();

final class MarkupRepositoryProvider
    extends
        $FunctionalProvider<
          MarkupRepository,
          MarkupRepository,
          MarkupRepository
        >
    with $Provider<MarkupRepository> {
  MarkupRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'markupRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$markupRepositoryHash();

  @$internal
  @override
  $ProviderElement<MarkupRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MarkupRepository create(Ref ref) {
    return markupRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarkupRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarkupRepository>(value),
    );
  }
}

String _$markupRepositoryHash() => r'9d89cafed9d7eb3c54e731aa26ea550fe46b3224';
