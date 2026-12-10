// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'view_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PageColumns)
final pageColumnsProvider = PageColumnsProvider._();

final class PageColumnsProvider
    extends $AsyncNotifierProvider<PageColumns, int> {
  PageColumnsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pageColumnsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pageColumnsHash();

  @$internal
  @override
  PageColumns create() => PageColumns();
}

String _$pageColumnsHash() => r'cec339c8556b421519bf9c559bbbc68e35524cff';

abstract class _$PageColumns extends $AsyncNotifier<int> {
  FutureOr<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<int>, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<int>, int>,
              AsyncValue<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(HiddenSuggestions)
final hiddenSuggestionsProvider = HiddenSuggestionsProvider._();

final class HiddenSuggestionsProvider
    extends $AsyncNotifierProvider<HiddenSuggestions, Set<String>> {
  HiddenSuggestionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hiddenSuggestionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hiddenSuggestionsHash();

  @$internal
  @override
  HiddenSuggestions create() => HiddenSuggestions();
}

String _$hiddenSuggestionsHash() => r'12313f674a6f439747f74888e0710179306945f4';

abstract class _$HiddenSuggestions extends $AsyncNotifier<Set<String>> {
  FutureOr<Set<String>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Set<String>>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Set<String>>, Set<String>>,
              AsyncValue<Set<String>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
