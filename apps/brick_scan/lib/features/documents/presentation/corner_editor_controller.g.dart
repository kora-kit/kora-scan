// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'corner_editor_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CornerEditorController)
final cornerEditorControllerProvider = CornerEditorControllerFamily._();

final class CornerEditorControllerProvider
    extends
        $AsyncNotifierProvider<
          CornerEditorController,
          Result<CornerEditorState, DocumentFailure>
        > {
  CornerEditorControllerProvider._({
    required CornerEditorControllerFamily super.from,
    required (String, String, bool) super.argument,
  }) : super(
         retry: null,
         name: r'cornerEditorControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$cornerEditorControllerHash();

  @override
  String toString() {
    return r'cornerEditorControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  CornerEditorController create() => CornerEditorController();

  @override
  bool operator ==(Object other) {
    return other is CornerEditorControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$cornerEditorControllerHash() =>
    r'591c6f3a57da3ad6223372038f88bfdfe0bce3e2';

final class CornerEditorControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          CornerEditorController,
          AsyncValue<Result<CornerEditorState, DocumentFailure>>,
          Result<CornerEditorState, DocumentFailure>,
          FutureOr<Result<CornerEditorState, DocumentFailure>>,
          (String, String, bool)
        > {
  CornerEditorControllerFamily._()
    : super(
        retry: null,
        name: r'cornerEditorControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CornerEditorControllerProvider call(
    String documentId,
    String pageId,
    bool back,
  ) => CornerEditorControllerProvider._(
    argument: (documentId, pageId, back),
    from: this,
  );

  @override
  String toString() => r'cornerEditorControllerProvider';
}

abstract class _$CornerEditorController
    extends $AsyncNotifier<Result<CornerEditorState, DocumentFailure>> {
  late final _$args = ref.$arg as (String, String, bool);
  String get documentId => _$args.$1;
  String get pageId => _$args.$2;
  bool get back => _$args.$3;

  FutureOr<Result<CornerEditorState, DocumentFailure>> build(
    String documentId,
    String pageId,
    bool back,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<CornerEditorState, DocumentFailure>>,
              Result<CornerEditorState, DocumentFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<CornerEditorState, DocumentFailure>>,
                Result<CornerEditorState, DocumentFailure>
              >,
              AsyncValue<Result<CornerEditorState, DocumentFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(_$args.$1, _$args.$2, _$args.$3),
    );
  }
}
