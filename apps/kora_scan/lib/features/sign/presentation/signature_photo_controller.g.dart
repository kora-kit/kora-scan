// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signature_photo_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SignaturePhotoController)
final signaturePhotoControllerProvider = SignaturePhotoControllerFamily._();

final class SignaturePhotoControllerProvider
    extends $NotifierProvider<SignaturePhotoController, SignaturePhotoState> {
  SignaturePhotoControllerProvider._({
    required SignaturePhotoControllerFamily super.from,
    required PhotoSource super.argument,
  }) : super(
         retry: null,
         name: r'signaturePhotoControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$signaturePhotoControllerHash();

  @override
  String toString() {
    return r'signaturePhotoControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SignaturePhotoController create() => SignaturePhotoController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignaturePhotoState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignaturePhotoState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SignaturePhotoControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$signaturePhotoControllerHash() =>
    r'9a4a7d7eea66407e291cb80b964bcbef20eb854a';

final class SignaturePhotoControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          SignaturePhotoController,
          SignaturePhotoState,
          SignaturePhotoState,
          SignaturePhotoState,
          PhotoSource
        > {
  SignaturePhotoControllerFamily._()
    : super(
        retry: null,
        name: r'signaturePhotoControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SignaturePhotoControllerProvider call(PhotoSource source) =>
      SignaturePhotoControllerProvider._(argument: source, from: this);

  @override
  String toString() => r'signaturePhotoControllerProvider';
}

abstract class _$SignaturePhotoController
    extends $Notifier<SignaturePhotoState> {
  late final _$args = ref.$arg as PhotoSource;
  PhotoSource get source => _$args;

  SignaturePhotoState build(PhotoSource source);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SignaturePhotoState, SignaturePhotoState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SignaturePhotoState, SignaturePhotoState>,
              SignaturePhotoState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
