// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(captureRepository)
final captureRepositoryProvider = CaptureRepositoryProvider._();

final class CaptureRepositoryProvider
    extends
        $FunctionalProvider<
          CaptureRepository,
          CaptureRepository,
          CaptureRepository
        >
    with $Provider<CaptureRepository> {
  CaptureRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'captureRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$captureRepositoryHash();

  @$internal
  @override
  $ProviderElement<CaptureRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CaptureRepository create(Ref ref) {
    return captureRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CaptureRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CaptureRepository>(value),
    );
  }
}

String _$captureRepositoryHash() => r'46b8a77487b948f2d79e038f7e90a6f5aa70bd9a';

@ProviderFor(pageCamera)
final pageCameraProvider = PageCameraProvider._();

final class PageCameraProvider
    extends $FunctionalProvider<PageCamera, PageCamera, PageCamera>
    with $Provider<PageCamera> {
  PageCameraProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pageCameraProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pageCameraHash();

  @$internal
  @override
  $ProviderElement<PageCamera> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PageCamera create(Ref ref) {
    return pageCamera(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PageCamera value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PageCamera>(value),
    );
  }
}

String _$pageCameraHash() => r'9ccc1ef28ab29f36a3d9e8f659673d17a5135622';

@ProviderFor(captureSettingsStore)
final captureSettingsStoreProvider = CaptureSettingsStoreProvider._();

final class CaptureSettingsStoreProvider
    extends
        $FunctionalProvider<
          CaptureSettingsStore,
          CaptureSettingsStore,
          CaptureSettingsStore
        >
    with $Provider<CaptureSettingsStore> {
  CaptureSettingsStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'captureSettingsStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$captureSettingsStoreHash();

  @$internal
  @override
  $ProviderElement<CaptureSettingsStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CaptureSettingsStore create(Ref ref) {
    return captureSettingsStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CaptureSettingsStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CaptureSettingsStore>(value),
    );
  }
}

String _$captureSettingsStoreHash() =>
    r'15d452127e697b57be00d3ba97c0a817fc23d667';

@ProviderFor(cameraIntroStore)
final cameraIntroStoreProvider = CameraIntroStoreProvider._();

final class CameraIntroStoreProvider
    extends
        $FunctionalProvider<
          CameraIntroStore,
          CameraIntroStore,
          CameraIntroStore
        >
    with $Provider<CameraIntroStore> {
  CameraIntroStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cameraIntroStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cameraIntroStoreHash();

  @$internal
  @override
  $ProviderElement<CameraIntroStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CameraIntroStore create(Ref ref) {
    return cameraIntroStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CameraIntroStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CameraIntroStore>(value),
    );
  }
}

String _$cameraIntroStoreHash() => r'cfe02fd9b1e1f209f9acdbacd6a66627fd0d1882';

@ProviderFor(captureClock)
final captureClockProvider = CaptureClockProvider._();

final class CaptureClockProvider
    extends
        $FunctionalProvider<
          DateTime Function(),
          DateTime Function(),
          DateTime Function()
        >
    with $Provider<DateTime Function()> {
  CaptureClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'captureClockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$captureClockHash();

  @$internal
  @override
  $ProviderElement<DateTime Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DateTime Function() create(Ref ref) {
    return captureClock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime Function()>(value),
    );
  }
}

String _$captureClockHash() => r'6bcb44a317c9f5cb5b875eb1ae2a159f4f06523c';
