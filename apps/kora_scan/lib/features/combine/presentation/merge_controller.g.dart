// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'merge_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MergeController)
final mergeControllerProvider = MergeControllerFamily._();

final class MergeControllerProvider
    extends $NotifierProvider<MergeController, MergeState> {
  MergeControllerProvider._({
    required MergeControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'mergeControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mergeControllerHash();

  @override
  String toString() {
    return r'mergeControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  MergeController create() => MergeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MergeState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MergeState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MergeControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mergeControllerHash() => r'd96deb134dcefacf3bc2c9e888efc7b4f068b15b';

final class MergeControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          MergeController,
          MergeState,
          MergeState,
          MergeState,
          String
        > {
  MergeControllerFamily._()
    : super(
        retry: null,
        name: r'mergeControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MergeControllerProvider call(String seed) =>
      MergeControllerProvider._(argument: seed, from: this);

  @override
  String toString() => r'mergeControllerProvider';
}

abstract class _$MergeController extends $Notifier<MergeState> {
  late final _$args = ref.$arg as String;
  String get seed => _$args;

  MergeState build(String seed);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MergeState, MergeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MergeState, MergeState>,
              MergeState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
