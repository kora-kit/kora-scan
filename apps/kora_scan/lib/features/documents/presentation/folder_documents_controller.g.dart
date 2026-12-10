// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'folder_documents_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FolderDocumentsController)
final folderDocumentsControllerProvider = FolderDocumentsControllerFamily._();

final class FolderDocumentsControllerProvider
    extends
        $AsyncNotifierProvider<
          FolderDocumentsController,
          Result<List<ScanDocument>, DocumentFailure>
        > {
  FolderDocumentsControllerProvider._({
    required FolderDocumentsControllerFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'folderDocumentsControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$folderDocumentsControllerHash();

  @override
  String toString() {
    return r'folderDocumentsControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FolderDocumentsController create() => FolderDocumentsController();

  @override
  bool operator ==(Object other) {
    return other is FolderDocumentsControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$folderDocumentsControllerHash() =>
    r'229970d2e36ade39bc01bc0cbca67a0b68094729';

final class FolderDocumentsControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          FolderDocumentsController,
          AsyncValue<Result<List<ScanDocument>, DocumentFailure>>,
          Result<List<ScanDocument>, DocumentFailure>,
          FutureOr<Result<List<ScanDocument>, DocumentFailure>>,
          String?
        > {
  FolderDocumentsControllerFamily._()
    : super(
        retry: null,
        name: r'folderDocumentsControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FolderDocumentsControllerProvider call(String? folderId) =>
      FolderDocumentsControllerProvider._(argument: folderId, from: this);

  @override
  String toString() => r'folderDocumentsControllerProvider';
}

abstract class _$FolderDocumentsController
    extends $AsyncNotifier<Result<List<ScanDocument>, DocumentFailure>> {
  late final _$args = ref.$arg as String?;
  String? get folderId => _$args;

  FutureOr<Result<List<ScanDocument>, DocumentFailure>> build(String? folderId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<List<ScanDocument>, DocumentFailure>>,
              Result<List<ScanDocument>, DocumentFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<List<ScanDocument>, DocumentFailure>>,
                Result<List<ScanDocument>, DocumentFailure>
              >,
              AsyncValue<Result<List<ScanDocument>, DocumentFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
