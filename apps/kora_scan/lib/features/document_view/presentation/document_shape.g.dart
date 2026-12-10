// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_shape.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(documentShape)
final documentShapeProvider = DocumentShapeFamily._();

final class DocumentShapeProvider
    extends $FunctionalProvider<DocumentShape?, DocumentShape?, DocumentShape?>
    with $Provider<DocumentShape?> {
  DocumentShapeProvider._({
    required DocumentShapeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'documentShapeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$documentShapeHash();

  @override
  String toString() {
    return r'documentShapeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<DocumentShape?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DocumentShape? create(Ref ref) {
    final argument = this.argument as String;
    return documentShape(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DocumentShape? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DocumentShape?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentShapeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$documentShapeHash() => r'b5e350d1f9df3a6d5b4bd8067e9fde6541115201';

final class DocumentShapeFamily extends $Family
    with $FunctionalFamilyOverride<DocumentShape?, String> {
  DocumentShapeFamily._()
    : super(
        retry: null,
        name: r'documentShapeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DocumentShapeProvider call(String documentId) =>
      DocumentShapeProvider._(argument: documentId, from: this);

  @override
  String toString() => r'documentShapeProvider';
}
