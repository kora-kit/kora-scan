// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finder_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FinderController)
final finderControllerProvider = FinderControllerFamily._();

final class FinderControllerProvider
    extends $NotifierProvider<FinderController, FinderState> {
  FinderControllerProvider._({
    required FinderControllerFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'finderControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$finderControllerHash();

  @override
  String toString() {
    return r'finderControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FinderController create() => FinderController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FinderState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FinderState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FinderControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$finderControllerHash() => r'b2fec7ad51579d841b9357cc40d14620df6203f3';

final class FinderControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          FinderController,
          FinderState,
          FinderState,
          FinderState,
          String?
        > {
  FinderControllerFamily._()
    : super(
        retry: null,
        name: r'finderControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FinderControllerProvider call(String? folderId) =>
      FinderControllerProvider._(argument: folderId, from: this);

  @override
  String toString() => r'finderControllerProvider';
}

abstract class _$FinderController extends $Notifier<FinderState> {
  late final _$args = ref.$arg as String?;
  String? get folderId => _$args;

  FinderState build(String? folderId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FinderState, FinderState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FinderState, FinderState>,
              FinderState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
