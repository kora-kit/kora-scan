// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_corner_editor.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CaptureCornerEditor)
final captureCornerEditorProvider = CaptureCornerEditorFamily._();

final class CaptureCornerEditorProvider
    extends
        $AsyncNotifierProvider<
          CaptureCornerEditor,
          Result<CaptureCornerState, CaptureFailure>
        > {
  CaptureCornerEditorProvider._({
    required CaptureCornerEditorFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'captureCornerEditorProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$captureCornerEditorHash();

  @override
  String toString() {
    return r'captureCornerEditorProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CaptureCornerEditor create() => CaptureCornerEditor();

  @override
  bool operator ==(Object other) {
    return other is CaptureCornerEditorProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$captureCornerEditorHash() =>
    r'881df8bdd95abac92928764ad73eb8a58cb1cf5a';

final class CaptureCornerEditorFamily extends $Family
    with
        $ClassFamilyOverride<
          CaptureCornerEditor,
          AsyncValue<Result<CaptureCornerState, CaptureFailure>>,
          Result<CaptureCornerState, CaptureFailure>,
          FutureOr<Result<CaptureCornerState, CaptureFailure>>,
          String
        > {
  CaptureCornerEditorFamily._()
    : super(
        retry: null,
        name: r'captureCornerEditorProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CaptureCornerEditorProvider call(String fileId) =>
      CaptureCornerEditorProvider._(argument: fileId, from: this);

  @override
  String toString() => r'captureCornerEditorProvider';
}

abstract class _$CaptureCornerEditor
    extends $AsyncNotifier<Result<CaptureCornerState, CaptureFailure>> {
  late final _$args = ref.$arg as String;
  String get fileId => _$args;

  FutureOr<Result<CaptureCornerState, CaptureFailure>> build(String fileId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<CaptureCornerState, CaptureFailure>>,
              Result<CaptureCornerState, CaptureFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<CaptureCornerState, CaptureFailure>>,
                Result<CaptureCornerState, CaptureFailure>
              >,
              AsyncValue<Result<CaptureCornerState, CaptureFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
