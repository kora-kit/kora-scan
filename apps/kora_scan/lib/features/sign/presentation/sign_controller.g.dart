// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SignController)
final signControllerProvider = SignControllerFamily._();

final class SignControllerProvider
    extends $NotifierProvider<SignController, SignState> {
  SignControllerProvider._({
    required SignControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'signControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$signControllerHash();

  @override
  String toString() {
    return r'signControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SignController create() => SignController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SignControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$signControllerHash() => r'61a93cfb04d21205766f7f07de56214bbbb6d271';

final class SignControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          SignController,
          SignState,
          SignState,
          SignState,
          String
        > {
  SignControllerFamily._()
    : super(
        retry: null,
        name: r'signControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SignControllerProvider call(String documentId) =>
      SignControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'signControllerProvider';
}

abstract class _$SignController extends $Notifier<SignState> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  SignState build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SignState, SignState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SignState, SignState>,
              SignState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
