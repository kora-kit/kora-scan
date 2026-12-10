// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'documents_to_photos_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DocumentsToPhotosController)
final documentsToPhotosControllerProvider =
    DocumentsToPhotosControllerProvider._();

final class DocumentsToPhotosControllerProvider
    extends
        $NotifierProvider<DocumentsToPhotosController, DocumentsToPhotosState> {
  DocumentsToPhotosControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'documentsToPhotosControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$documentsToPhotosControllerHash();

  @$internal
  @override
  DocumentsToPhotosController create() => DocumentsToPhotosController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DocumentsToPhotosState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DocumentsToPhotosState>(value),
    );
  }
}

String _$documentsToPhotosControllerHash() =>
    r'5494b4c2424deb59c5475d79c983f76c3a150623';

abstract class _$DocumentsToPhotosController
    extends $Notifier<DocumentsToPhotosState> {
  DocumentsToPhotosState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<DocumentsToPhotosState, DocumentsToPhotosState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DocumentsToPhotosState, DocumentsToPhotosState>,
              DocumentsToPhotosState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
