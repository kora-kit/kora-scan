import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'search_controller.g.dart';

const searchPause = Duration(milliseconds: 300);

typedef SearchAsk = ({String query, bool everywhere});

@riverpod
class SearchQuery extends _$SearchQuery {
  @override
  SearchAsk build() => (query: '', everywhere: false);

  SearchAsk get ask => state;

  set ask(SearchAsk ask) => state = ask;
}

@riverpod
Future<Result<List<SearchHit>?, TextFailure>> searchResults(
  Ref ref,
  String? folderId,
) async {
  final ask = ref.watch(searchQueryProvider);
  if (ask.query.trim().isEmpty) return const Ok(null);
  var replaced = false;
  ref.onDispose(() => replaced = true);
  await Future<void>.delayed(searchPause);
  if (replaced) return const Ok(null);
  final result = await ref
      .read(textRepositoryProvider)
      .search(ask.query, folderId: ask.everywhere ? null : folderId);
  return switch (result) {
    Ok(:final value) => Ok(value),
    Err(:final failure) => Err(failure),
  };
}
