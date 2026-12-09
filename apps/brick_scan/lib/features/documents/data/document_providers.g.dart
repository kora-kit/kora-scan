// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(documentRepository)
final documentRepositoryProvider = DocumentRepositoryProvider._();

final class DocumentRepositoryProvider
    extends
        $FunctionalProvider<
          DocumentRepository,
          DocumentRepository,
          DocumentRepository
        >
    with $Provider<DocumentRepository> {
  DocumentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'documentRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$documentRepositoryHash();

  @$internal
  @override
  $ProviderElement<DocumentRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DocumentRepository create(Ref ref) {
    return documentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DocumentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DocumentRepository>(value),
    );
  }
}

String _$documentRepositoryHash() =>
    r'26c9fc76b2a856775de34cce655894551660e8eb';

@ProviderFor(pictureConverter)
final pictureConverterProvider = PictureConverterProvider._();

final class PictureConverterProvider
    extends
        $FunctionalProvider<
          PictureConverter,
          PictureConverter,
          PictureConverter
        >
    with $Provider<PictureConverter> {
  PictureConverterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pictureConverterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pictureConverterHash();

  @$internal
  @override
  $ProviderElement<PictureConverter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PictureConverter create(Ref ref) {
    return pictureConverter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PictureConverter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PictureConverter>(value),
    );
  }
}

String _$pictureConverterHash() => r'1f4e079a10a30350b6b733743dbe60cad51cc1c4';

@ProviderFor(pageImageSource)
final pageImageSourceProvider = PageImageSourceProvider._();

final class PageImageSourceProvider
    extends
        $FunctionalProvider<PageImageSource, PageImageSource, PageImageSource>
    with $Provider<PageImageSource> {
  PageImageSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pageImageSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pageImageSourceHash();

  @$internal
  @override
  $ProviderElement<PageImageSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PageImageSource create(Ref ref) {
    return pageImageSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PageImageSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PageImageSource>(value),
    );
  }
}

String _$pageImageSourceHash() => r'b031c692c3cde4a4107abefc4969aaa96778e83f';
