// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_codes.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pageCodes)
final pageCodesProvider = PageCodesFamily._();

final class PageCodesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<List<PageCode>, DocumentFailure>>,
          Result<List<PageCode>, DocumentFailure>,
          FutureOr<Result<List<PageCode>, DocumentFailure>>
        >
    with
        $FutureModifier<Result<List<PageCode>, DocumentFailure>>,
        $FutureProvider<Result<List<PageCode>, DocumentFailure>> {
  PageCodesProvider._({
    required PageCodesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'pageCodesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pageCodesHash();

  @override
  String toString() {
    return r'pageCodesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<List<PageCode>, DocumentFailure>>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<List<PageCode>, DocumentFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return pageCodes(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PageCodesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pageCodesHash() => r'3d32fec9409a5eb20cc79716ddf3c54941763a80';

final class PageCodesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<List<PageCode>, DocumentFailure>>,
          String
        > {
  PageCodesFamily._()
    : super(
        retry: null,
        name: r'pageCodesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PageCodesProvider call(String pageId) =>
      PageCodesProvider._(argument: pageId, from: this);

  @override
  String toString() => r'pageCodesProvider';
}
