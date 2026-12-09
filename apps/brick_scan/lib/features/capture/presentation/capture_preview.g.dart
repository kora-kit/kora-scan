// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capture_preview.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(capturePreview)
final capturePreviewProvider = CapturePreviewFamily._();

final class CapturePreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<Uint8List, CaptureFailure>>,
          Result<Uint8List, CaptureFailure>,
          FutureOr<Result<Uint8List, CaptureFailure>>
        >
    with
        $FutureModifier<Result<Uint8List, CaptureFailure>>,
        $FutureProvider<Result<Uint8List, CaptureFailure>> {
  CapturePreviewProvider._({
    required CapturePreviewFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'capturePreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$capturePreviewHash();

  @override
  String toString() {
    return r'capturePreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<Uint8List, CaptureFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<Uint8List, CaptureFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return capturePreview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CapturePreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$capturePreviewHash() => r'2507f46a5db4859aaf3c3dddf8df30d00cd75a73';

final class CapturePreviewFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<Uint8List, CaptureFailure>>,
          String
        > {
  CapturePreviewFamily._()
    : super(
        retry: null,
        name: r'capturePreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CapturePreviewProvider call(String fileId) =>
      CapturePreviewProvider._(argument: fileId, from: this);

  @override
  String toString() => r'capturePreviewProvider';
}

@ProviderFor(madeDocumentPreview)
final madeDocumentPreviewProvider = MadeDocumentPreviewFamily._();

final class MadeDocumentPreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<Uint8List, CaptureFailure>>,
          Result<Uint8List, CaptureFailure>,
          FutureOr<Result<Uint8List, CaptureFailure>>
        >
    with
        $FutureModifier<Result<Uint8List, CaptureFailure>>,
        $FutureProvider<Result<Uint8List, CaptureFailure>> {
  MadeDocumentPreviewProvider._({
    required MadeDocumentPreviewFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'madeDocumentPreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$madeDocumentPreviewHash();

  @override
  String toString() {
    return r'madeDocumentPreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<Uint8List, CaptureFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<Uint8List, CaptureFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return madeDocumentPreview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MadeDocumentPreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$madeDocumentPreviewHash() =>
    r'37812c2116deda6446712863bdffe28121a0e121';

final class MadeDocumentPreviewFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<Uint8List, CaptureFailure>>,
          String
        > {
  MadeDocumentPreviewFamily._()
    : super(
        retry: null,
        name: r'madeDocumentPreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MadeDocumentPreviewProvider call(String documentId) =>
      MadeDocumentPreviewProvider._(argument: documentId, from: this);

  @override
  String toString() => r'madeDocumentPreviewProvider';
}

@ProviderFor(capturePagePreview)
final capturePagePreviewProvider = CapturePagePreviewFamily._();

final class CapturePagePreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<Uint8List, CaptureFailure>>,
          Result<Uint8List, CaptureFailure>,
          FutureOr<Result<Uint8List, CaptureFailure>>
        >
    with
        $FutureModifier<Result<Uint8List, CaptureFailure>>,
        $FutureProvider<Result<Uint8List, CaptureFailure>> {
  CapturePagePreviewProvider._({
    required CapturePagePreviewFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'capturePagePreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$capturePagePreviewHash();

  @override
  String toString() {
    return r'capturePagePreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<Uint8List, CaptureFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<Uint8List, CaptureFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return capturePagePreview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CapturePagePreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$capturePagePreviewHash() =>
    r'ac395ffaf481b3e10463cdcae0dea6d7a288dab3';

final class CapturePagePreviewFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<Uint8List, CaptureFailure>>,
          String
        > {
  CapturePagePreviewFamily._()
    : super(
        retry: null,
        name: r'capturePagePreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CapturePagePreviewProvider call(String fileId) =>
      CapturePagePreviewProvider._(argument: fileId, from: this);

  @override
  String toString() => r'capturePagePreviewProvider';
}

@ProviderFor(madeDocumentPagePreview)
final madeDocumentPagePreviewProvider = MadeDocumentPagePreviewFamily._();

final class MadeDocumentPagePreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<Uint8List, CaptureFailure>>,
          Result<Uint8List, CaptureFailure>,
          FutureOr<Result<Uint8List, CaptureFailure>>
        >
    with
        $FutureModifier<Result<Uint8List, CaptureFailure>>,
        $FutureProvider<Result<Uint8List, CaptureFailure>> {
  MadeDocumentPagePreviewProvider._({
    required MadeDocumentPagePreviewFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'madeDocumentPagePreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$madeDocumentPagePreviewHash();

  @override
  String toString() {
    return r'madeDocumentPagePreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<Uint8List, CaptureFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<Uint8List, CaptureFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return madeDocumentPagePreview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MadeDocumentPagePreviewProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$madeDocumentPagePreviewHash() =>
    r'197791981a1763b077a8d23a1f60e2cf9179906b';

final class MadeDocumentPagePreviewFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<Uint8List, CaptureFailure>>,
          String
        > {
  MadeDocumentPagePreviewFamily._()
    : super(
        retry: null,
        name: r'madeDocumentPagePreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MadeDocumentPagePreviewProvider call(String documentId) =>
      MadeDocumentPagePreviewProvider._(argument: documentId, from: this);

  @override
  String toString() => r'madeDocumentPagePreviewProvider';
}

@ProviderFor(pendingCaptureCount)
final pendingCaptureCountProvider = PendingCaptureCountProvider._();

final class PendingCaptureCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  PendingCaptureCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingCaptureCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingCaptureCountHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return pendingCaptureCount(ref);
  }
}

String _$pendingCaptureCountHash() =>
    r'd091ea1c800cbb63141b383cfeaba1fcb5dd4a82';
