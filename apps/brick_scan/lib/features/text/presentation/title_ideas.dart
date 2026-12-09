import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/contact_card.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'title_ideas.g.dart';

const maxTitleIdeas = 3;

@riverpod
Future<TitleIdeas> titleIdeas(Ref ref, String documentId) async {
  final result = await ref
      .watch(textRepositoryProvider)
      .suggestTitles(documentId);
  return switch (result) {
    Ok(:final value) => value,
    Err() => (headings: const <String>[], date: null),
  };
}

List<String> titleChoices(AppLocalizations l10n, TitleIdeas ideas) {
  if (ideas.headings.isEmpty) return const [];
  final date = ideas.date;
  return [
    ideas.headings.first,
    if (date != null) l10n.titleIdeaDated(ideas.headings.first, date),
    ...ideas.headings.skip(1),
  ].take(maxTitleIdeas).toList();
}
