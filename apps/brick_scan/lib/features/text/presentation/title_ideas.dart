import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'title_ideas.g.dart';

const maxTitleIdeas = 3;

@riverpod
Future<({List<String> headings, DateTime? date})> titleIdeas(
  Ref ref,
  String documentId,
) async {
  final result = await ref
      .watch(textRepositoryProvider)
      .suggestTitles(documentId);
  return switch (result) {
    Ok(:final value) => value,
    Err() => (headings: const <String>[], date: null),
  };
}

class TitleIdeaChips extends ConsumerWidget {
  const new({required this.documentId, required this.onPicked, super.key});

  final String documentId;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final ideas = ref.watch(titleIdeasProvider(documentId)).value;
    if (ideas == null || ideas.headings.isEmpty) return const SizedBox.shrink();
    final date = ideas.date;
    final titles = [
      ideas.headings.first,
      if (date != null) l10n.titleIdeaDated(ideas.headings.first, date),
      ...ideas.headings.skip(1),
    ].take(maxTitleIdeas);
    return Padding(
      padding: EdgeInsets.only(top: spacing.sm),
      child: Semantics(
        label: l10n.titleIdeasLabel,
        container: true,
        child: Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            for (final title in titles)
              BrickChip(
                label: title,
                icon: Icons.auto_awesome_outlined,
                onTap: () => onPicked(title),
              ),
          ],
        ),
      ),
    );
  }
}
