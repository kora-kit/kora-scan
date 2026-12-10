// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'print_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(printRepository)
final printRepositoryProvider = PrintRepositoryProvider._();

final class PrintRepositoryProvider
    extends
        $FunctionalProvider<PrintRepository, PrintRepository, PrintRepository>
    with $Provider<PrintRepository> {
  PrintRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'printRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$printRepositoryHash();

  @$internal
  @override
  $ProviderElement<PrintRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PrintRepository create(Ref ref) {
    return printRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrintRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrintRepository>(value),
    );
  }
}

String _$printRepositoryHash() => r'8b5e66cc8f72eeea05eee8300e8c8974e21547f9';

@ProviderFor(pagePrinter)
final pagePrinterProvider = PagePrinterProvider._();

final class PagePrinterProvider
    extends $FunctionalProvider<PagePrinter, PagePrinter, PagePrinter>
    with $Provider<PagePrinter> {
  PagePrinterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pagePrinterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pagePrinterHash();

  @$internal
  @override
  $ProviderElement<PagePrinter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PagePrinter create(Ref ref) {
    return pagePrinter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PagePrinter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PagePrinter>(value),
    );
  }
}

String _$pagePrinterHash() => r'1bd4c461f48199e0dd1fa09a12b51193a7a0f49f';
