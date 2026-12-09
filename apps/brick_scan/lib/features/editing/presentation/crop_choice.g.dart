// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crop_choice.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LastCrop)
final lastCropProvider = LastCropProvider._();

final class LastCropProvider extends $NotifierProvider<LastCrop, CropTool> {
  LastCropProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastCropProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastCropHash();

  @$internal
  @override
  LastCrop create() => LastCrop();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CropTool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CropTool>(value),
    );
  }
}

String _$lastCropHash() => r'2ff43a7fecf1d9d2015c3cbe3055e8ad7bcfce39';

abstract class _$LastCrop extends $Notifier<CropTool> {
  CropTool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CropTool, CropTool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CropTool, CropTool>,
              CropTool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
