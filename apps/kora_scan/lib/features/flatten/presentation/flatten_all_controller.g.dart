// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flatten_all_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FlattenAllController)
final flattenAllControllerProvider = FlattenAllControllerFamily._();

final class FlattenAllControllerProvider
    extends $NotifierProvider<FlattenAllController, FlattenAllState> {
  FlattenAllControllerProvider._({
    required FlattenAllControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'flattenAllControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$flattenAllControllerHash();

  @override
  String toString() {
    return r'flattenAllControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FlattenAllController create() => FlattenAllController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FlattenAllState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FlattenAllState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FlattenAllControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$flattenAllControllerHash() =>
    r'7cb8fe77cf924c9525de4b8ee40617711147fab6';

final class FlattenAllControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          FlattenAllController,
          FlattenAllState,
          FlattenAllState,
          FlattenAllState,
          String
        > {
  FlattenAllControllerFamily._()
    : super(
        retry: null,
        name: r'flattenAllControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FlattenAllControllerProvider call(String documentId) =>
      FlattenAllControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'flattenAllControllerProvider';
}

abstract class _$FlattenAllController extends $Notifier<FlattenAllState> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  FlattenAllState build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FlattenAllState, FlattenAllState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FlattenAllState, FlattenAllState>,
              FlattenAllState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
