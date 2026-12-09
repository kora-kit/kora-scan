import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/presentation/view_settings.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/features/text/presentation/text_status_controller.dart';
import 'package:brick_scan/features/text/presentation/title_ideas.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
            BrickTone.neutral,
            Icons.manage_search_rounded,
          )
        : switch (summary.stage) {
            TextStage.reading || TextStage.waiting => (
              l10n.documentTextWaiting,
              BrickTone.neutral,
              Icons.hourglass_empty_rounded,
            ),
            TextStage.stopped => (
              l10n.documentTextStopped,
              BrickTone.neutral,
              Icons.pause_rounded,
            ),
            TextStage.failed => (
              l10n.documentTextFailed(summary.failed),
              BrickTone.warning,
              Icons.warning_amber_rounded,
            ),
            TextStage.done => (
              l10n.documentTextDone,
              BrickTone.success,
              Icons.check_rounded,
            ),
            TextStage.none => (
              l10n.documentTextNone,
              BrickTone.neutral,
              Icons.text_snippet_outlined,
            ),
          };
    return BrickPressable(
      onTap: onOpen,
      semanticLabel: label,
      borderRadius: context.brick.radius.pill,
      child: ExcludeSemantics(
        child: BrickStatusChip(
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
    final spacing = context.brick.spacing;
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
    return BrickCard(
      tone: BrickCardTone.tinted,
      padding: EdgeInsets.all(spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.documentSuggestionsTitle,
                  style: context.brick.typography.label,
                ),
              ),
              BrickIconButton(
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
                BrickChip(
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
