// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_preview.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pagePreview)
final pagePreviewProvider = PagePreviewFamily._();

final class PagePreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<Uint8List, DocumentFailure>>,
          Result<Uint8List, DocumentFailure>,
          FutureOr<Result<Uint8List, DocumentFailure>>
        >
    with
        $FutureModifier<Result<Uint8List, DocumentFailure>>,
        $FutureProvider<Result<Uint8List, DocumentFailure>> {
  PagePreviewProvider._({
    required PagePreviewFamily super.from,
    required ScanPage super.argument,
  }) : super(
         retry: null,
         name: r'pagePreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pagePreviewHash();

  @override
  String toString() {
    return r'pagePreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<Uint8List, DocumentFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<Uint8List, DocumentFailure>> create(Ref ref) {
    final argument = this.argument as ScanPage;
    return pagePreview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PagePreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pagePreviewHash() => r'f66ed7d1f93f8fcef01b8cabd549f8f080ce2803';

final class PagePreviewFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<Uint8List, DocumentFailure>>,
          ScanPage
        > {
  PagePreviewFamily._()
    : super(
        retry: null,
        name: r'pagePreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PagePreviewProvider call(ScanPage page) =>
      PagePreviewProvider._(argument: page, from: this);

  @override
  String toString() => r'pagePreviewProvider';
}

@ProviderFor(pageWithoutLook)
final pageWithoutLookProvider = PageWithoutLookFamily._();

final class PageWithoutLookProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<Uint8List, DocumentFailure>>,
          Result<Uint8List, DocumentFailure>,
          FutureOr<Result<Uint8List, DocumentFailure>>
        >
    with
        $FutureModifier<Result<Uint8List, DocumentFailure>>,
        $FutureProvider<Result<Uint8List, DocumentFailure>> {
  PageWithoutLookProvider._({
    required PageWithoutLookFamily super.from,
    required ScanPage super.argument,
  }) : super(
         retry: null,
         name: r'pageWithoutLookProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pageWithoutLookHash();

  @override
  String toString() {
    return r'pageWithoutLookProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<Uint8List, DocumentFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<Uint8List, DocumentFailure>> create(Ref ref) {
    final argument = this.argument as ScanPage;
    return pageWithoutLook(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PageWithoutLookProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pageWithoutLookHash() => r'74fc492387f9135bb7407a42703a13b2f0d926cf';

final class PageWithoutLookFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<Uint8List, DocumentFailure>>,
          ScanPage
        > {
  PageWithoutLookFamily._()
    : super(
        retry: null,
        name: r'pageWithoutLookProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PageWithoutLookProvider call(ScanPage page) =>
      PageWithoutLookProvider._(argument: page, from: this);

  @override
  String toString() => r'pageWithoutLookProvider';
}
