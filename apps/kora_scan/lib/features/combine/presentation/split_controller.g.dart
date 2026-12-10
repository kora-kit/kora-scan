// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'split_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SplitController)
final splitControllerProvider = SplitControllerFamily._();

final class SplitControllerProvider
    extends $NotifierProvider<SplitController, SplitState> {
  SplitControllerProvider._({
    required SplitControllerFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'splitControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$splitControllerHash();

  @override
  String toString() {
    return r'splitControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  SplitController create() => SplitController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SplitState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SplitState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SplitControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$splitControllerHash() => r'f9a2d987b0bd4979f619207fb8184683845a835a';

final class SplitControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          SplitController,
          SplitState,
          SplitState,
          SplitState,
          (String, String)
        > {
  SplitControllerFamily._()
    : super(
        retry: null,
        name: r'splitControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SplitControllerProvider call(String documentId, String picked) =>
      SplitControllerProvider._(argument: (documentId, picked), from: this);

  @override
  String toString() => r'splitControllerProvider';
}

abstract class _$SplitController extends $Notifier<SplitState> {
  late final _$args = ref.$arg as (String, String);
  String get documentId => _$args.$1;
  String get picked => _$args.$2;

  SplitState build(String documentId, String picked);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SplitState, SplitState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SplitState, SplitState>,
              SplitState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
