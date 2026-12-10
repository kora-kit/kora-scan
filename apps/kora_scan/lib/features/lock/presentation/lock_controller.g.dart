// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lock_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LockController)
final lockControllerProvider = LockControllerProvider._();

final class LockControllerProvider
    extends $NotifierProvider<LockController, LockState> {
  LockControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lockControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lockControllerHash();

  @$internal
  @override
  LockController create() => LockController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LockState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LockState>(value),
    );
  }
}

String _$lockControllerHash() => r'daf2301ce167c904c69b4d8a44f903e30f860e0e';

abstract class _$LockController extends $Notifier<LockState> {
  LockState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LockState, LockState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LockState, LockState>,
              LockState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
