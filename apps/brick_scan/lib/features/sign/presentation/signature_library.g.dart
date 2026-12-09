// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signature_library.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SignatureLibrary)
final signatureLibraryProvider = SignatureLibraryProvider._();

final class SignatureLibraryProvider
    extends
        $AsyncNotifierProvider<
          SignatureLibrary,
          Result<List<SavedSignature>, SignFailure>
        > {
  SignatureLibraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signatureLibraryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signatureLibraryHash();

  @$internal
  @override
  SignatureLibrary create() => SignatureLibrary();
}

String _$signatureLibraryHash() => r'c4cafa1733a56e10aa2f6a6e738bafb74b1332d7';

abstract class _$SignatureLibrary
    extends $AsyncNotifier<Result<List<SavedSignature>, SignFailure>> {
  FutureOr<Result<List<SavedSignature>, SignFailure>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<List<SavedSignature>, SignFailure>>,
              Result<List<SavedSignature>, SignFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<List<SavedSignature>, SignFailure>>,
                Result<List<SavedSignature>, SignFailure>
              >,
              AsyncValue<Result<List<SavedSignature>, SignFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(signatureInk)
final signatureInkProvider = SignatureInkFamily._();

final class SignatureInkProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<Uint8List, SignFailure>>,
          Result<Uint8List, SignFailure>,
          FutureOr<Result<Uint8List, SignFailure>>
        >
    with
        $FutureModifier<Result<Uint8List, SignFailure>>,
        $FutureProvider<Result<Uint8List, SignFailure>> {
  SignatureInkProvider._({
    required SignatureInkFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'signatureInkProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$signatureInkHash();

  @override
  String toString() {
    return r'signatureInkProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<Uint8List, SignFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<Uint8List, SignFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return signatureInk(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SignatureInkProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$signatureInkHash() => r'0bf7ebbe3fa2965b0c91bb084ed765e5862da9ef';

final class SignatureInkFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<Uint8List, SignFailure>>,
          String
        > {
  SignatureInkFamily._()
    : super(
        retry: null,
        name: r'signatureInkProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SignatureInkProvider call(String id) =>
      SignatureInkProvider._(argument: id, from: this);

  @override
  String toString() => r'signatureInkProvider';
}

@ProviderFor(signPage)
final signPageProvider = SignPageFamily._();

final class SignPageProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<SignPage, SignFailure>>,
          Result<SignPage, SignFailure>,
          FutureOr<Result<SignPage, SignFailure>>
        >
    with
        $FutureModifier<Result<SignPage, SignFailure>>,
        $FutureProvider<Result<SignPage, SignFailure>> {
  SignPageProvider._({
    required SignPageFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'signPageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$signPageHash();

  @override
  String toString() {
    return r'signPageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<SignPage, SignFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<SignPage, SignFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return signPage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SignPageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$signPageHash() => r'07d78c93e568b6cca30f5b5663d5eb70717bc9d4';

final class SignPageFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<SignPage, SignFailure>>,
          String
        > {
  SignPageFamily._()
    : super(
        retry: null,
        name: r'signPageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SignPageProvider call(String pageId) =>
      SignPageProvider._(argument: pageId, from: this);

  @override
  String toString() => r'signPageProvider';
}

@ProviderFor(stampInk)
final stampInkProvider = StampInkFamily._();

final class StampInkProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<TextStamp, SignFailure>>,
          Result<TextStamp, SignFailure>,
          FutureOr<Result<TextStamp, SignFailure>>
        >
    with
        $FutureModifier<Result<TextStamp, SignFailure>>,
        $FutureProvider<Result<TextStamp, SignFailure>> {
  StampInkProvider._({
    required StampInkFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'stampInkProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stampInkHash();

  @override
  String toString() {
    return r'stampInkProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<TextStamp, SignFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<TextStamp, SignFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return stampInk(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StampInkProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stampInkHash() => r'978bd2bff0b6de7679e3d8c821b60e3fb198557f';

final class StampInkFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<TextStamp, SignFailure>>,
          String
        > {
  StampInkFamily._()
    : super(
        retry: null,
        name: r'stampInkProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  StampInkProvider call(String text) =>
      StampInkProvider._(argument: text, from: this);

  @override
  String toString() => r'stampInkProvider';
}
