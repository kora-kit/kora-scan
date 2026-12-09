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
    required String? super.argument,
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

String _$captureControllerHash() => r'b942e11c2244a0b36bba4c69a84ef3a680fa3047';

final class CaptureControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          CaptureController,
          CaptureState,
          CaptureState,
          CaptureState,
          String?
        > {
  CaptureControllerFamily._()
    : super(
        retry: null,
        name: r'captureControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CaptureControllerProvider call(String? folderId) =>
      CaptureControllerProvider._(argument: folderId, from: this);

  @override
  String toString() => r'captureControllerProvider';
}

abstract class _$CaptureController extends $Notifier<CaptureState> {
  late final _$args = ref.$arg as String?;
  String? get folderId => _$args;

  CaptureState build(String? folderId);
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

@ProviderFor(pendingCaptureCount)
final pendingCaptureCountProvider = PendingCaptureCountProvider._();

final class PendingCaptureCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  PendingCaptureCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingCaptureCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingCaptureCountHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return pendingCaptureCount(ref);
  }
}

String _$pendingCaptureCountHash() =>
    r'd091ea1c800cbb63141b383cfeaba1fcb5dd4a82';
