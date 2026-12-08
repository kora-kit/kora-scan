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
    r'4660255310aae143349454e36f710e03286a2bfd';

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
