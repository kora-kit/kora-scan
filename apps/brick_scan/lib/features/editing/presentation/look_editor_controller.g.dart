// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'look_editor_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LookEditorController)
final lookEditorControllerProvider = LookEditorControllerFamily._();

final class LookEditorControllerProvider
    extends
        $AsyncNotifierProvider<
          LookEditorController,
          Result<LookEditorState, DocumentFailure>
        > {
  LookEditorControllerProvider._({
    required LookEditorControllerFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'lookEditorControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$lookEditorControllerHash();

  @override
  String toString() {
    return r'lookEditorControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  LookEditorController create() => LookEditorController();

  @override
  bool operator ==(Object other) {
    return other is LookEditorControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lookEditorControllerHash() =>
    r'4d4f46ec3625505738dbdead2515799591382d9f';

final class LookEditorControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          LookEditorController,
          AsyncValue<Result<LookEditorState, DocumentFailure>>,
          Result<LookEditorState, DocumentFailure>,
          FutureOr<Result<LookEditorState, DocumentFailure>>,
          (String, String)
        > {
  LookEditorControllerFamily._()
    : super(
        retry: null,
        name: r'lookEditorControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LookEditorControllerProvider call(String documentId, String pageId) =>
      LookEditorControllerProvider._(
        argument: (documentId, pageId),
        from: this,
      );

  @override
  String toString() => r'lookEditorControllerProvider';
}

abstract class _$LookEditorController
    extends $AsyncNotifier<Result<LookEditorState, DocumentFailure>> {
  late final _$args = ref.$arg as (String, String);
  String get documentId => _$args.$1;
  String get pageId => _$args.$2;

  FutureOr<Result<LookEditorState, DocumentFailure>> build(
    String documentId,
    String pageId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<LookEditorState, DocumentFailure>>,
              Result<LookEditorState, DocumentFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<LookEditorState, DocumentFailure>>,
                Result<LookEditorState, DocumentFailure>
              >,
              AsyncValue<Result<LookEditorState, DocumentFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
