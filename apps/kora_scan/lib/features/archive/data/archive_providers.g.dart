// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'archive_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(archiveRepository)
final archiveRepositoryProvider = ArchiveRepositoryProvider._();

final class ArchiveRepositoryProvider
    extends
        $FunctionalProvider<
          ArchiveRepository,
          ArchiveRepository,
          ArchiveRepository
        >
    with $Provider<ArchiveRepository> {
  ArchiveRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'archiveRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$archiveRepositoryHash();

  @$internal
  @override
  $ProviderElement<ArchiveRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ArchiveRepository create(Ref ref) {
    return archiveRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ArchiveRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ArchiveRepository>(value),
    );
  }
}

String _$archiveRepositoryHash() => r'7a4062b1e6b9b081eac9a48371f9fb8aceb07918';

@ProviderFor(archiveFileSource)
final archiveFileSourceProvider = ArchiveFileSourceProvider._();

final class ArchiveFileSourceProvider
    extends
        $FunctionalProvider<
          ArchiveFileSource,
          ArchiveFileSource,
          ArchiveFileSource
        >
    with $Provider<ArchiveFileSource> {
  ArchiveFileSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'archiveFileSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$archiveFileSourceHash();

  @$internal
  @override
  $ProviderElement<ArchiveFileSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ArchiveFileSource create(Ref ref) {
    return archiveFileSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ArchiveFileSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ArchiveFileSource>(value),
    );
  }
}

String _$archiveFileSourceHash() => r'e8311da7836fe1a0b0b58677de11b75d4f59d606';
