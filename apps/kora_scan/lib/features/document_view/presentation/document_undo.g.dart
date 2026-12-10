// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_undo.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DocumentUndo)
final documentUndoProvider = DocumentUndoFamily._();

final class DocumentUndoProvider
    extends $NotifierProvider<DocumentUndo, UndoOffer?> {
  DocumentUndoProvider._({
    required DocumentUndoFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'documentUndoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$documentUndoHash();

  @override
  String toString() {
    return r'documentUndoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DocumentUndo create() => DocumentUndo();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UndoOffer? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UndoOffer?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentUndoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$documentUndoHash() => r'cb9a3607f72dd7cf4856cdbdbaf4aff76de36516';

final class DocumentUndoFamily extends $Family
    with
        $ClassFamilyOverride<
          DocumentUndo,
          UndoOffer?,
          UndoOffer?,
          UndoOffer?,
          String
        > {
  DocumentUndoFamily._()
    : super(
        retry: null,
        name: r'documentUndoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DocumentUndoProvider call(String documentId) =>
      DocumentUndoProvider._(argument: documentId, from: this);

  @override
  String toString() => r'documentUndoProvider';
}

abstract class _$DocumentUndo extends $Notifier<UndoOffer?> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  UndoOffer? build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<UndoOffer?, UndoOffer?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<UndoOffer?, UndoOffer?>,
              UndoOffer?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
