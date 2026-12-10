import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/text/presentation/title_ideas.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class TitleChoiceChips extends ConsumerWidget {
  const new({
    required this.documentId,
    required this.chosen,
    required this.onPicked,
    super.key,
  });

  final String documentId;
  final String chosen;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final ideas = ref.watch(titleIdeasProvider(documentId)).value;
    final titles = ideas == null ? const <String>[] : titleChoices(l10n, ideas);
    if (titles.isEmpty) return const SizedBox.shrink();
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
              KoraChip(
                label: title,
                icon: Icons.auto_awesome_outlined,
                selected: title == chosen,
                onTap: () => onPicked(title),
              ),
          ],
        ),
      ),
    );
  }
}
