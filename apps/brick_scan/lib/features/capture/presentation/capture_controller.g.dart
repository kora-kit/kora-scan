// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CaptureController)
final captureControllerProvider = CaptureControllerFamily._();

final class CaptureControllerProvider
    extends $NotifierProvider<CaptureController, CaptureState> {
  CaptureControllerProvider._({
    required CaptureControllerFamily super.from,
    required CaptureTarget super.argument,
  }) : super(
         retry: null,
         name: r'captureControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$captureControllerHash();

  @override
  String toString() {
    return r'captureControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CaptureController create() => CaptureController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CaptureState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CaptureState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CaptureControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$captureControllerHash() => r'fd569b76744861c11e610c43eb21f1df4be14d49';

final class CaptureControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          CaptureController,
          CaptureState,
          CaptureState,
          CaptureState,
          CaptureTarget
        > {
  CaptureControllerFamily._()
    : super(
        retry: null,
        name: r'captureControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CaptureControllerProvider call(CaptureTarget target) =>
      CaptureControllerProvider._(argument: target, from: this);

  @override
  String toString() => r'captureControllerProvider';
}

abstract class _$CaptureController extends $Notifier<CaptureState> {
  late final _$args = ref.$arg as CaptureTarget;
  CaptureTarget get target => _$args;

  CaptureState build(CaptureTarget target);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CaptureState, CaptureState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CaptureState, CaptureState>,
              CaptureState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
