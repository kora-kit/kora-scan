// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_reading.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(documentReading)
final documentReadingProvider = DocumentReadingFamily._();

final class DocumentReadingProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<List<PageReading>, DocumentFailure>>,
          Result<List<PageReading>, DocumentFailure>,
          FutureOr<Result<List<PageReading>, DocumentFailure>>
        >
    with
        $FutureModifier<Result<List<PageReading>, DocumentFailure>>,
        $FutureProvider<Result<List<PageReading>, DocumentFailure>> {
  DocumentReadingProvider._({
    required DocumentReadingFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'documentReadingProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$documentReadingHash();

  @override
  String toString() {
    return r'documentReadingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<List<PageReading>, DocumentFailure>>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<List<PageReading>, DocumentFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return documentReading(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentReadingProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$documentReadingHash() => r'15fc035093a964f48dc0c6bd4016533920201607';

final class DocumentReadingFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<List<PageReading>, DocumentFailure>>,
          String
        > {
  DocumentReadingFamily._()
    : super(
        retry: null,
        name: r'documentReadingProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DocumentReadingProvider call(String documentId) =>
      DocumentReadingProvider._(argument: documentId, from: this);

  @override
  String toString() => r'documentReadingProvider';
}
