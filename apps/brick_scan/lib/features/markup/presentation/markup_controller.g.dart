// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'markup_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MarkupController)
final markupControllerProvider = MarkupControllerFamily._();

final class MarkupControllerProvider
    extends $NotifierProvider<MarkupController, MarkupState> {
  MarkupControllerProvider._({
    required MarkupControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'markupControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$markupControllerHash();

  @override
  String toString() {
    return r'markupControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  MarkupController create() => MarkupController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarkupState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarkupState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MarkupControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$markupControllerHash() => r'a802c58c561a5848a6a2c63996d6331a72fc2e0a';

final class MarkupControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          MarkupController,
          MarkupState,
          MarkupState,
          MarkupState,
          String
        > {
  MarkupControllerFamily._()
    : super(
        retry: null,
        name: r'markupControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MarkupControllerProvider call(String pageId) =>
      MarkupControllerProvider._(argument: pageId, from: this);

  @override
  String toString() => r'markupControllerProvider';
}

abstract class _$MarkupController extends $Notifier<MarkupState> {
  late final _$args = ref.$arg as String;
  String get pageId => _$args;

  MarkupState build(String pageId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MarkupState, MarkupState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MarkupState, MarkupState>,
              MarkupState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
