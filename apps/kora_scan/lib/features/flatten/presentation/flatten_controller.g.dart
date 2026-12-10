// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flatten_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FlattenController)
final flattenControllerProvider = FlattenControllerFamily._();

final class FlattenControllerProvider
    extends $NotifierProvider<FlattenController, FlattenState> {
  FlattenControllerProvider._({
    required FlattenControllerFamily super.from,
    required (String, {String? documentId}) super.argument,
  }) : super(
         retry: null,
         name: r'flattenControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$flattenControllerHash();

  @override
  String toString() {
    return r'flattenControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  FlattenController create() => FlattenController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FlattenState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FlattenState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FlattenControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$flattenControllerHash() => r'795defc40809147e45c283391d9fea58c33e269b';

final class FlattenControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          FlattenController,
          FlattenState,
          FlattenState,
          FlattenState,
          (String, {String? documentId})
        > {
  FlattenControllerFamily._()
    : super(
        retry: null,
        name: r'flattenControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FlattenControllerProvider call(String pageId, {String? documentId}) =>
      FlattenControllerProvider._(
        argument: (pageId, documentId: documentId),
        from: this,
      );

  @override
  String toString() => r'flattenControllerProvider';
}

abstract class _$FlattenController extends $Notifier<FlattenState> {
  late final _$args = ref.$arg as (String, {String? documentId});
  String get pageId => _$args.$1;
  String? get documentId => _$args.documentId;

  FlattenState build(String pageId, {String? documentId});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FlattenState, FlattenState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FlattenState, FlattenState>,
              FlattenState,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(_$args.$1, documentId: _$args.documentId),
    );
  }
}
