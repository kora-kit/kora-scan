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

String _$captureRepositoryHash() => r'706b79d3da98733aaeaa60969e0cc431b28b0491';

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

@ProviderFor(captureModeStore)
final captureModeStoreProvider = CaptureModeStoreProvider._();

final class CaptureModeStoreProvider
    extends
        $FunctionalProvider<
          CaptureModeStore,
          CaptureModeStore,
          CaptureModeStore
        >
    with $Provider<CaptureModeStore> {
  CaptureModeStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'captureModeStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$captureModeStoreHash();

  @$internal
  @override
  $ProviderElement<CaptureModeStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CaptureModeStore create(Ref ref) {
    return captureModeStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CaptureModeStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CaptureModeStore>(value),
    );
  }
}

String _$captureModeStoreHash() => r'a10b723c79568a5b62f5f93eee4dadfed149946f';

@ProviderFor(autoCaptureStore)
final autoCaptureStoreProvider = AutoCaptureStoreProvider._();

final class AutoCaptureStoreProvider
    extends
        $FunctionalProvider<
          AutoCaptureStore,
          AutoCaptureStore,
          AutoCaptureStore
        >
    with $Provider<AutoCaptureStore> {
  AutoCaptureStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoCaptureStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoCaptureStoreHash();

  @$internal
  @override
  $ProviderElement<AutoCaptureStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AutoCaptureStore create(Ref ref) {
    return autoCaptureStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AutoCaptureStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AutoCaptureStore>(value),
    );
  }
}

String _$autoCaptureStoreHash() => r'52c120e82f9ab40368b5481b944f0a7aabfb323e';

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
