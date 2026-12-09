// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'combine_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CombineController)
final combineControllerProvider = CombineControllerFamily._();

final class CombineControllerProvider
    extends $NotifierProvider<CombineController, CombineState> {
  CombineControllerProvider._({
    required CombineControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'combineControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$combineControllerHash();

  @override
  String toString() {
    return r'combineControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CombineController create() => CombineController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CombineState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CombineState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CombineControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$combineControllerHash() => r'39ff1781aa6dc34b02b3fceb99401aaf8df0ae37';

final class CombineControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          CombineController,
          CombineState,
          CombineState,
          CombineState,
          String
        > {
  CombineControllerFamily._()
    : super(
        retry: null,
        name: r'combineControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CombineControllerProvider call(String documentId) =>
      CombineControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'combineControllerProvider';
}

abstract class _$CombineController extends $Notifier<CombineState> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  CombineState build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CombineState, CombineState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CombineState, CombineState>,
              CombineState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
