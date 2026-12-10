// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recent_tools.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RecentTools)
final recentToolsProvider = RecentToolsProvider._();

final class RecentToolsProvider
    extends $NotifierProvider<RecentTools, List<ScanTool>> {
  RecentToolsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentToolsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentToolsHash();

  @$internal
  @override
  RecentTools create() => RecentTools();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ScanTool> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ScanTool>>(value),
    );
  }
}

String _$recentToolsHash() => r'5467cb461149e94031b49a5241525333550b0854';

abstract class _$RecentTools extends $Notifier<List<ScanTool>> {
  List<ScanTool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<ScanTool>, List<ScanTool>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<ScanTool>, List<ScanTool>>,
              List<ScanTool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
