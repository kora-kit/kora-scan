// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(libraryRepository)
final libraryRepositoryProvider = LibraryRepositoryProvider._();

final class LibraryRepositoryProvider
    extends
        $FunctionalProvider<
          LibraryRepository,
          LibraryRepository,
          LibraryRepository
        >
    with $Provider<LibraryRepository> {
  LibraryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryRepositoryHash();

  @$internal
  @override
  $ProviderElement<LibraryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LibraryRepository create(Ref ref) {
    return libraryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryRepository>(value),
    );
  }
}

String _$libraryRepositoryHash() => r'9f3943bf426f8544021a9c2a02df4f8746f40757';

@ProviderFor(libraryPreferences)
final libraryPreferencesProvider = LibraryPreferencesProvider._();

final class LibraryPreferencesProvider
    extends
        $FunctionalProvider<
          LibraryPreferences,
          LibraryPreferences,
          LibraryPreferences
        >
    with $Provider<LibraryPreferences> {
  LibraryPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryPreferencesHash();

  @$internal
  @override
  $ProviderElement<LibraryPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LibraryPreferences create(Ref ref) {
    return libraryPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryPreferences>(value),
    );
  }
}

String _$libraryPreferencesHash() =>
    r'b2a929356ff810d4fabbe42e25cfcbfa55d7ed93';
