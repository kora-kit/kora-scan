// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_settings_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CaptureSettingsController)
final captureSettingsControllerProvider = CaptureSettingsControllerProvider._();

final class CaptureSettingsControllerProvider
    extends $AsyncNotifierProvider<CaptureSettingsController, CaptureSettings> {
  CaptureSettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'captureSettingsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$captureSettingsControllerHash();

  @$internal
  @override
  CaptureSettingsController create() => CaptureSettingsController();
}

String _$captureSettingsControllerHash() =>
    r'c395b9fff96469c34c336e4b12e5e6ac0249ea96';

abstract class _$CaptureSettingsController
    extends $AsyncNotifier<CaptureSettings> {
  FutureOr<CaptureSettings> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<CaptureSettings>, CaptureSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<CaptureSettings>, CaptureSettings>,
              AsyncValue<CaptureSettings>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
