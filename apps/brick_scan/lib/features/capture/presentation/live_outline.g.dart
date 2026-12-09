// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_outline.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LiveOutline)
final liveOutlineProvider = LiveOutlineProvider._();

final class LiveOutlineProvider
    extends $NotifierProvider<LiveOutline, LiveView> {
  LiveOutlineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveOutlineProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveOutlineHash();

  @$internal
  @override
  LiveOutline create() => LiveOutline();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveView value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveView>(value),
    );
  }
}

String _$liveOutlineHash() => r'fc7b6270060dccf196911e8618c960a5b2db95ef';

abstract class _$LiveOutline extends $Notifier<LiveView> {
  LiveView build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LiveView, LiveView>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LiveView, LiveView>,
              LiveView,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
