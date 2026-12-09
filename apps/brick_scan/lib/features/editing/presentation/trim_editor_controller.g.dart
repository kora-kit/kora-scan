// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trim_editor_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TrimEditorController)
final trimEditorControllerProvider = TrimEditorControllerFamily._();

final class TrimEditorControllerProvider
    extends
        $AsyncNotifierProvider<
          TrimEditorController,
          Result<TrimEditorState, DocumentFailure>
        > {
  TrimEditorControllerProvider._({
    required TrimEditorControllerFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'trimEditorControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$trimEditorControllerHash();

  @override
  String toString() {
    return r'trimEditorControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  TrimEditorController create() => TrimEditorController();

  @override
  bool operator ==(Object other) {
    return other is TrimEditorControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$trimEditorControllerHash() =>
    r'cc83d45cb20e70e2e67b688c9e8072b26466b286';

final class TrimEditorControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          TrimEditorController,
          AsyncValue<Result<TrimEditorState, DocumentFailure>>,
          Result<TrimEditorState, DocumentFailure>,
          FutureOr<Result<TrimEditorState, DocumentFailure>>,
          (String, String)
        > {
  TrimEditorControllerFamily._()
    : super(
        retry: null,
        name: r'trimEditorControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TrimEditorControllerProvider call(String documentId, String pageId) =>
      TrimEditorControllerProvider._(
        argument: (documentId, pageId),
        from: this,
      );

  @override
  String toString() => r'trimEditorControllerProvider';
}

abstract class _$TrimEditorController
    extends $AsyncNotifier<Result<TrimEditorState, DocumentFailure>> {
  late final _$args = ref.$arg as (String, String);
  String get documentId => _$args.$1;
  String get pageId => _$args.$2;

  FutureOr<Result<TrimEditorState, DocumentFailure>> build(
    String documentId,
    String pageId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<TrimEditorState, DocumentFailure>>,
              Result<TrimEditorState, DocumentFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<TrimEditorState, DocumentFailure>>,
                Result<TrimEditorState, DocumentFailure>
              >,
              AsyncValue<Result<TrimEditorState, DocumentFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
