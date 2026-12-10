// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'redact_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(redactRepository)
final redactRepositoryProvider = RedactRepositoryProvider._();

final class RedactRepositoryProvider
    extends
        $FunctionalProvider<
          RedactRepository,
          RedactRepository,
          RedactRepository
        >
    with $Provider<RedactRepository> {
  RedactRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'redactRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$redactRepositoryHash();

  @$internal
  @override
  $ProviderElement<RedactRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RedactRepository create(Ref ref) {
    return redactRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RedactRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RedactRepository>(value),
    );
  }
}

String _$redactRepositoryHash() => r'01b7dfab9f46b31de33a5a522b3abfc4544f5085';
