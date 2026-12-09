// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DocumentNotice)
final documentNoticeProvider = DocumentNoticeFamily._();

final class DocumentNoticeProvider
    extends $NotifierProvider<DocumentNotice, DocumentFailure?> {
  DocumentNoticeProvider._({
    required DocumentNoticeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'documentNoticeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$documentNoticeHash();

  @override
  String toString() {
    return r'documentNoticeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DocumentNotice create() => DocumentNotice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DocumentFailure? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DocumentFailure?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentNoticeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$documentNoticeHash() => r'4fc8d99ee431974132599c8d9a68137f3dd33109';

final class DocumentNoticeFamily extends $Family
    with
        $ClassFamilyOverride<
          DocumentNotice,
          DocumentFailure?,
          DocumentFailure?,
          DocumentFailure?,
          String
        > {
  DocumentNoticeFamily._()
    : super(
        retry: null,
        name: r'documentNoticeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DocumentNoticeProvider call(String documentId) =>
      DocumentNoticeProvider._(argument: documentId, from: this);

  @override
  String toString() => r'documentNoticeProvider';
}

abstract class _$DocumentNotice extends $Notifier<DocumentFailure?> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  DocumentFailure? build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DocumentFailure?, DocumentFailure?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DocumentFailure?, DocumentFailure?>,
              DocumentFailure?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(DocumentController)
final documentControllerProvider = DocumentControllerFamily._();

final class DocumentControllerProvider
    extends
        $AsyncNotifierProvider<
          DocumentController,
          Result<DocumentDetail, DocumentFailure>
        > {
  DocumentControllerProvider._({
    required DocumentControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'documentControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$documentControllerHash();

  @override
  String toString() {
    return r'documentControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DocumentController create() => DocumentController();

  @override
  bool operator ==(Object other) {
    return other is DocumentControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$documentControllerHash() =>
    r'a34e073c3c0eabb196d696097e5d40e91039edde';

final class DocumentControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          DocumentController,
          AsyncValue<Result<DocumentDetail, DocumentFailure>>,
          Result<DocumentDetail, DocumentFailure>,
          FutureOr<Result<DocumentDetail, DocumentFailure>>,
          String
        > {
  DocumentControllerFamily._()
    : super(
        retry: null,
        name: r'documentControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DocumentControllerProvider call(String documentId) =>
      DocumentControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'documentControllerProvider';
}

abstract class _$DocumentController
    extends $AsyncNotifier<Result<DocumentDetail, DocumentFailure>> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  FutureOr<Result<DocumentDetail, DocumentFailure>> build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<DocumentDetail, DocumentFailure>>,
              Result<DocumentDetail, DocumentFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<DocumentDetail, DocumentFailure>>,
                Result<DocumentDetail, DocumentFailure>
              >,
              AsyncValue<Result<DocumentDetail, DocumentFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
