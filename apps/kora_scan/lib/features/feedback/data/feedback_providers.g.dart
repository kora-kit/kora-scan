// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(feedbackOutbox)
final feedbackOutboxProvider = FeedbackOutboxProvider._();

final class FeedbackOutboxProvider
    extends $FunctionalProvider<FeedbackOutbox, FeedbackOutbox, FeedbackOutbox>
    with $Provider<FeedbackOutbox> {
  FeedbackOutboxProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedbackOutboxProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedbackOutboxHash();

  @$internal
  @override
  $ProviderElement<FeedbackOutbox> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FeedbackOutbox create(Ref ref) {
    return feedbackOutbox(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedbackOutbox value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedbackOutbox>(value),
    );
  }
}

String _$feedbackOutboxHash() => r'f355eade34ce125481ea7196b04361d9a773f210';

@ProviderFor(pictureWorkshop)
final pictureWorkshopProvider = PictureWorkshopProvider._();

final class PictureWorkshopProvider
    extends
        $FunctionalProvider<PictureWorkshop, PictureWorkshop, PictureWorkshop>
    with $Provider<PictureWorkshop> {
  PictureWorkshopProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pictureWorkshopProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pictureWorkshopHash();

  @$internal
  @override
  $ProviderElement<PictureWorkshop> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PictureWorkshop create(Ref ref) {
    return pictureWorkshop(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PictureWorkshop value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PictureWorkshop>(value),
    );
  }
}

String _$pictureWorkshopHash() => r'b87609927b88bb23195c4ce8868ff581ec236bd4';

@ProviderFor(deviceSource)
final deviceSourceProvider = DeviceSourceProvider._();

final class DeviceSourceProvider
    extends $FunctionalProvider<DeviceSource, DeviceSource, DeviceSource>
    with $Provider<DeviceSource> {
  DeviceSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceSourceHash();

  @$internal
  @override
  $ProviderElement<DeviceSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceSource create(Ref ref) {
    return deviceSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceSource>(value),
    );
  }
}

String _$deviceSourceHash() => r'74af2edebec2ed04cc350a3ab90b98b6c4bacee3';

@ProviderFor(feedbackChannels)
final feedbackChannelsProvider = FeedbackChannelsProvider._();

final class FeedbackChannelsProvider
    extends
        $FunctionalProvider<
          FeedbackChannels,
          FeedbackChannels,
          FeedbackChannels
        >
    with $Provider<FeedbackChannels> {
  FeedbackChannelsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedbackChannelsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedbackChannelsHash();

  @$internal
  @override
  $ProviderElement<FeedbackChannels> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FeedbackChannels create(Ref ref) {
    return feedbackChannels(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedbackChannels value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedbackChannels>(value),
    );
  }
}

String _$feedbackChannelsHash() => r'36c998f185f443482c1b357d10ca3347ad3a9b91';
