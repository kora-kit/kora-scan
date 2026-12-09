// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_save_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(photoSaver)
final photoSaverProvider = PhotoSaverProvider._();

final class PhotoSaverProvider
    extends $FunctionalProvider<PhotoSaver, PhotoSaver, PhotoSaver>
    with $Provider<PhotoSaver> {
  PhotoSaverProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoSaverProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoSaverHash();

  @$internal
  @override
  $ProviderElement<PhotoSaver> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhotoSaver create(Ref ref) {
    return photoSaver(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoSaver value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoSaver>(value),
    );
  }
}

String _$photoSaverHash() => r'b07c49b585cc6e5773bb6268b4d938cf6e6b4506';
