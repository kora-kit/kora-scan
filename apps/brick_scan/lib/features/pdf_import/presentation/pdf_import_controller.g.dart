// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_import_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PdfImportController)
final pdfImportControllerProvider = PdfImportControllerFamily._();

final class PdfImportControllerProvider
    extends $NotifierProvider<PdfImportController, bool> {
  PdfImportControllerProvider._({
    required PdfImportControllerFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'pdfImportControllerProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pdfImportControllerHash();

  @override
  String toString() {
    return r'pdfImportControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PdfImportController create() => PdfImportController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PdfImportControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pdfImportControllerHash() =>
    r'52847395d1419452b018bc575cbeaa63e524186d';

final class PdfImportControllerFamily extends $Family
    with $ClassFamilyOverride<PdfImportController, bool, bool, bool, String?> {
  PdfImportControllerFamily._()
    : super(
        retry: null,
        name: r'pdfImportControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  PdfImportControllerProvider call(String? folderId) =>
      PdfImportControllerProvider._(argument: folderId, from: this);

  @override
  String toString() => r'pdfImportControllerProvider';
}

abstract class _$PdfImportController extends $Notifier<bool> {
  late final _$args = ref.$arg as String?;
  String? get folderId => _$args;

  bool build(String? folderId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
