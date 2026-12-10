// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'long_picture_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(longPictureRepository)
final longPictureRepositoryProvider = LongPictureRepositoryProvider._();

final class LongPictureRepositoryProvider
    extends
        $FunctionalProvider<
          LongPictureRepository,
          LongPictureRepository,
          LongPictureRepository
        >
    with $Provider<LongPictureRepository> {
  LongPictureRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'longPictureRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$longPictureRepositoryHash();

  @$internal
  @override
  $ProviderElement<LongPictureRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LongPictureRepository create(Ref ref) {
    return longPictureRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LongPictureRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LongPictureRepository>(value),
    );
  }
}

String _$longPictureRepositoryHash() =>
    r'a3a5e74e24a1cd4436f10487324fc99e4347d827';
