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
    extends $NotifierProvider<LiveOutline, OutlineView> {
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
  Override overrideWithValue(OutlineView value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutlineView>(value),
    );
  }
}

String _$liveOutlineHash() => r'b85070b808df02ee3a6bdaad0b37098c54a013ec';

abstract class _$LiveOutline extends $Notifier<OutlineView> {
  OutlineView build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<OutlineView, OutlineView>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<OutlineView, OutlineView>,
              OutlineView,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
