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
