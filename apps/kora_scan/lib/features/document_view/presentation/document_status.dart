import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/document_view/presentation/view_settings.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/text/domain/text_summary.dart';
import 'package:kora_scan/features/text/presentation/text_status_controller.dart';
import 'package:kora_scan/features/text/presentation/title_ideas.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class RecognitionChip extends ConsumerWidget {
  const new({required this.documentId, required this.onOpen, super.key});

  final String documentId;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = switch (ref.watch(textStatusProvider(documentId))) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    if (status == null || status.summary.total == 0) {
      return const SizedBox.shrink();
    }
    final summary = status.summary;
    final run = status.run;
    final (label, tone, icon) = run != null
        ? (
            l10n.documentTextReading(run.done, run.total),
            KoraTone.neutral,
            Icons.manage_search_rounded,
          )
        : switch (summary.stage) {
            TextStage.reading || TextStage.waiting => (
              l10n.documentTextWaiting,
              KoraTone.neutral,
              Icons.hourglass_empty_rounded,
            ),
            TextStage.stopped => (
              l10n.documentTextStopped,
              KoraTone.neutral,
              Icons.pause_rounded,
            ),
            TextStage.failed => (
              l10n.documentTextFailed(summary.failed),
              KoraTone.warning,
              Icons.warning_amber_rounded,
            ),
            TextStage.done => (
              l10n.documentTextDone,
              KoraTone.success,
              Icons.check_rounded,
            ),
            TextStage.none => (
              l10n.documentTextNone,
              KoraTone.neutral,
              Icons.text_snippet_outlined,
            ),
          };
    return KoraPressable(
      onTap: onOpen,
      semanticLabel: label,
      borderRadius: context.kora.radius.pill,
      child: ExcludeSemantics(
        child: KoraStatusChip(
          label: label,
          tone: tone,
          icon: icon,
          live: run != null,
        ),
      ),
    );
  }
}

class TitleSuggestions extends ConsumerWidget {
  const new({required this.document, required this.onUse, super.key});

  final ScanDocument document;
  final ValueChanged<String> onUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final hidden = ref.watch(hiddenSuggestionsProvider).value;
    if (!document.titleIsDefault ||
        hidden == null ||
        hidden.contains(document.id)) {
      return const SizedBox.shrink();
    }
    final ideas = ref.watch(titleIdeasProvider(document.id)).value;
    final titles = ideas == null ? const <String>[] : titleChoices(l10n, ideas);
    if (titles.isEmpty) {
      return const SizedBox.shrink();
    }
    return KoraCard(
      tone: KoraCardTone.tinted,
      padding: EdgeInsets.all(spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.documentSuggestionsTitle,
                  style: context.kora.typography.label,
                ),
              ),
              KoraIconButton(
                icon: Icons.close_rounded,
                label: l10n.documentSuggestionsHide,
                onPressed: () => ref
                    .read(hiddenSuggestionsProvider.notifier)
                    .hide(document.id),
              ),
            ],
          ),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              for (final title in titles)
                KoraChip(
                  label: title,
                  icon: Icons.auto_awesome_outlined,
                  onTap: () => onUse(title),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
