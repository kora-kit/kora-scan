// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'erase_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EraseController)
final eraseControllerProvider = EraseControllerFamily._();

final class EraseControllerProvider
    extends $NotifierProvider<EraseController, EraseState> {
  EraseControllerProvider._({
    required EraseControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'eraseControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eraseControllerHash();

  @override
  String toString() {
    return r'eraseControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  EraseController create() => EraseController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EraseState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EraseState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EraseControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eraseControllerHash() => r'607b99f2e4b6cad4382f592dcbbdcb91d7fdfd19';

final class EraseControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          EraseController,
          EraseState,
          EraseState,
          EraseState,
          String
        > {
  EraseControllerFamily._()
    : super(
        retry: null,
        name: r'eraseControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  EraseControllerProvider call(String pageId) =>
      EraseControllerProvider._(argument: pageId, from: this);

  @override
  String toString() => r'eraseControllerProvider';
}

abstract class _$EraseController extends $Notifier<EraseState> {
  late final _$args = ref.$arg as String;
  String get pageId => _$args;

  EraseState build(String pageId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EraseState, EraseState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EraseState, EraseState>,
              EraseState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
