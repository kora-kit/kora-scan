// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_facts_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(documentFacts)
final documentFactsProvider = DocumentFactsFamily._();

final class DocumentFactsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<DocumentFacts, DocumentFailure>>,
          Result<DocumentFacts, DocumentFailure>,
          FutureOr<Result<DocumentFacts, DocumentFailure>>
        >
    with
        $FutureModifier<Result<DocumentFacts, DocumentFailure>>,
        $FutureProvider<Result<DocumentFacts, DocumentFailure>> {
  DocumentFactsProvider._({
    required DocumentFactsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'documentFactsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$documentFactsHash();

  @override
  String toString() {
    return r'documentFactsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<DocumentFacts, DocumentFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<DocumentFacts, DocumentFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return documentFacts(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentFactsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$documentFactsHash() => r'1422db26f2d51bfc8902dcdfc7b0060cce567d7f';

final class DocumentFactsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<DocumentFacts, DocumentFailure>>,
          String
        > {
  DocumentFactsFamily._()
    : super(
        retry: null,
        name: r'documentFactsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DocumentFactsProvider call(String documentId) =>
      DocumentFactsProvider._(argument: documentId, from: this);

  @override
  String toString() => r'documentFactsProvider';
}

@ProviderFor(folderName)
final folderNameProvider = FolderNameFamily._();

final class FolderNameProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  FolderNameProvider._({
    required FolderNameFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'folderNameProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$folderNameHash();

  @override
  String toString() {
    return r'folderNameProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    final argument = this.argument as String?;
    return folderName(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FolderNameProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$folderNameHash() => r'40e00c5819daed686d76e6595ef07c68fab4f27a';

final class FolderNameFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String?>, String?> {
  FolderNameFamily._()
    : super(
        retry: null,
        name: r'folderNameProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FolderNameProvider call(String? folderId) =>
      FolderNameProvider._(argument: folderId, from: this);

  @override
  String toString() => r'folderNameProvider';
}
