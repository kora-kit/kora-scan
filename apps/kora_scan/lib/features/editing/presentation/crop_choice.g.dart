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

String _$lastCropHash() => r'1600bf3ea87f6026eedf7240fe4907eea90f8b29';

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
