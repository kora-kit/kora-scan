// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finder_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(finderRepository)
final finderRepositoryProvider = FinderRepositoryProvider._();

final class FinderRepositoryProvider
    extends
        $FunctionalProvider<
          FinderRepository,
          FinderRepository,
          FinderRepository
        >
    with $Provider<FinderRepository> {
  FinderRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'finderRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$finderRepositoryHash();

  @$internal
  @override
  $ProviderElement<FinderRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FinderRepository create(Ref ref) {
    return finderRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FinderRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FinderRepository>(value),
    );
  }
}

String _$finderRepositoryHash() => r'398067d7fce7409ecf46c15153aea537bd4c2310';

@ProviderFor(photoLibrary)
final photoLibraryProvider = PhotoLibraryProvider._();

final class PhotoLibraryProvider
    extends $FunctionalProvider<PhotoLibrary, PhotoLibrary, PhotoLibrary>
    with $Provider<PhotoLibrary> {
  PhotoLibraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoLibraryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoLibraryHash();

  @$internal
  @override
  $ProviderElement<PhotoLibrary> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhotoLibrary create(Ref ref) {
    return photoLibrary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoLibrary value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoLibrary>(value),
    );
  }
}

String _$photoLibraryHash() => r'515d5669f9a232f866df25be9ec391deadac3e35';

@ProviderFor(finderIntroStore)
final finderIntroStoreProvider = FinderIntroStoreProvider._();

final class FinderIntroStoreProvider
    extends
        $FunctionalProvider<
          FinderIntroStore,
          FinderIntroStore,
          FinderIntroStore
        >
    with $Provider<FinderIntroStore> {
  FinderIntroStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'finderIntroStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$finderIntroStoreHash();

  @$internal
  @override
  $ProviderElement<FinderIntroStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FinderIntroStore create(Ref ref) {
    return finderIntroStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FinderIntroStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FinderIntroStore>(value),
    );
  }
}

String _$finderIntroStoreHash() => r'0bd8fe9a7d46bf940b6df2a3fe6cf87bffe55f15';
