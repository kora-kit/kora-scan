// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_import_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pdfImportRepository)
final pdfImportRepositoryProvider = PdfImportRepositoryProvider._();

final class PdfImportRepositoryProvider
    extends
        $FunctionalProvider<
          PdfImportRepository,
          PdfImportRepository,
          PdfImportRepository
        >
    with $Provider<PdfImportRepository> {
  PdfImportRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pdfImportRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pdfImportRepositoryHash();

  @$internal
  @override
  $ProviderElement<PdfImportRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PdfImportRepository create(Ref ref) {
    return pdfImportRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PdfImportRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PdfImportRepository>(value),
    );
  }
}

String _$pdfImportRepositoryHash() =>
    r'8e7ce9def388b7e81c66e283e27cd7c584aca160';

@ProviderFor(pdfFileSource)
final pdfFileSourceProvider = PdfFileSourceProvider._();

final class PdfFileSourceProvider
    extends $FunctionalProvider<PdfFileSource, PdfFileSource, PdfFileSource>
    with $Provider<PdfFileSource> {
  PdfFileSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pdfFileSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pdfFileSourceHash();

  @$internal
  @override
  $ProviderElement<PdfFileSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PdfFileSource create(Ref ref) {
    return pdfFileSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PdfFileSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PdfFileSource>(value),
    );
  }
}

String _$pdfFileSourceHash() => r'ec8bfbab5cf1cb7b7ca742dddd05d041e926ef55';

@ProviderFor(textFileSource)
final textFileSourceProvider = TextFileSourceProvider._();

final class TextFileSourceProvider
    extends $FunctionalProvider<PdfFileSource, PdfFileSource, PdfFileSource>
    with $Provider<PdfFileSource> {
  TextFileSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textFileSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textFileSourceHash();

  @$internal
  @override
  $ProviderElement<PdfFileSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PdfFileSource create(Ref ref) {
    return textFileSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PdfFileSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PdfFileSource>(value),
    );
  }
}

String _$textFileSourceHash() => r'eb5003d0f7d37296cbe17bd5c20d88094f7f8e8e';
