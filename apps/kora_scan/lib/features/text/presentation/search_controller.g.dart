// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SearchQuery)
final searchQueryProvider = SearchQueryProvider._();

final class SearchQueryProvider
    extends $NotifierProvider<SearchQuery, SearchAsk> {
  SearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchQueryHash();

  @$internal
  @override
  SearchQuery create() => SearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchAsk value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchAsk>(value),
    );
  }
}

String _$searchQueryHash() => r'a7c2e6ceb18f6aec906fdd7a5f2d6012a947e5db';

abstract class _$SearchQuery extends $Notifier<SearchAsk> {
  SearchAsk build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchAsk, SearchAsk>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchAsk, SearchAsk>,
              SearchAsk,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(searchResults)
final searchResultsProvider = SearchResultsFamily._();

final class SearchResultsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<List<SearchHit>?, TextFailure>>,
          Result<List<SearchHit>?, TextFailure>,
          FutureOr<Result<List<SearchHit>?, TextFailure>>
        >
    with
        $FutureModifier<Result<List<SearchHit>?, TextFailure>>,
        $FutureProvider<Result<List<SearchHit>?, TextFailure>> {
  SearchResultsProvider._({
    required SearchResultsFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'searchResultsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$searchResultsHash();

  @override
  String toString() {
    return r'searchResultsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<List<SearchHit>?, TextFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<List<SearchHit>?, TextFailure>> create(Ref ref) {
    final argument = this.argument as String?;
    return searchResults(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchResultsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchResultsHash() => r'e86f26f0724d8b19627c1b07662dd246c74d9f99';

final class SearchResultsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<List<SearchHit>?, TextFailure>>,
          String?
        > {
  SearchResultsFamily._()
    : super(
        retry: null,
        name: r'searchResultsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SearchResultsProvider call(String? folderId) =>
      SearchResultsProvider._(argument: folderId, from: this);

  @override
  String toString() => r'searchResultsProvider';
}
