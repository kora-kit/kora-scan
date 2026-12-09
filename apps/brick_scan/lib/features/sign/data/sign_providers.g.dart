// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(signRepository)
final signRepositoryProvider = SignRepositoryProvider._();

final class SignRepositoryProvider
    extends $FunctionalProvider<SignRepository, SignRepository, SignRepository>
    with $Provider<SignRepository> {
  SignRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signRepositoryHash();

  @$internal
  @override
  $ProviderElement<SignRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SignRepository create(Ref ref) {
    return signRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignRepository>(value),
    );
  }
}

String _$signRepositoryHash() => r'932320d3882b96294b55c45d953d65c6af71914a';

@ProviderFor(screenPosture)
final screenPostureProvider = ScreenPostureProvider._();

final class ScreenPostureProvider
    extends $FunctionalProvider<ScreenPosture, ScreenPosture, ScreenPosture>
    with $Provider<ScreenPosture> {
  ScreenPostureProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'screenPostureProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$screenPostureHash();

  @$internal
  @override
  $ProviderElement<ScreenPosture> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScreenPosture create(Ref ref) {
    return screenPosture(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScreenPosture value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScreenPosture>(value),
    );
  }
}

String _$screenPostureHash() => r'd69326e7fa2d9bf8ee9d68095e0cc970cb501cf7';
