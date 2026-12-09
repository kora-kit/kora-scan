import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/document_view/presentation/document_facts_controller.dart';
import 'package:brick_scan/features/document_view/presentation/language_sheet.dart';
import 'package:brick_scan/features/document_view/presentation/recognition_pages.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:brick_scan/features/text/presentation/text_status_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class RecognitionSheet extends ConsumerWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) =>
      BrickBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).documentRecognitionTitle,
        closeLabel: AppLocalizations.of(context).documentInfoClose,
        builder: (_) => RecognitionSheet(document: document),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final status = switch (ref.watch(textStatusProvider(document.id))) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    if (status == null) {
      return BrickSkeleton.block(height: spacing.xxxl);
    }
    final summary = status.summary;
    final run = status.run;
    final queue = ref.read(textQueueProvider.notifier);
    final stage = summary.stage;
    final busy =
        run != null || stage == TextStage.reading || stage == TextStage.waiting;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickProgress(
          label: busy
              ? l10n.documentRecognitionReading
              : l10n.documentRecognitionIdle,
          value: summary.total == 0 ? 0 : summary.done / summary.total,
          detail: l10n.textPagesRead(summary.done, summary.total),
          cancelLabel: busy ? l10n.documentRecognitionStop : null,
          onCancel: busy ? () => queue.stop(document.id) : null,
        ),
        SizedBox(height: spacing.md),
        RecognitionPages(
          summary: summary,
          onOpen: (pageId) {
            Navigator.of(context).pop();
            unawaited(
              context.push(
                AppRoutes.pageViewLocation(document.id, pageId: pageId),
              ),
            );
          },
        ),
        SizedBox(height: spacing.md),
        if (stage == TextStage.stopped)
          BrickButton(
            label: l10n.documentRecognitionResume,
            expand: true,
            onPressed: () => queue.read(document.id),
          ),
        if (summary.failed > 0)
          BrickButton(
            label: l10n.documentRecognitionRetry(summary.failed),
            variant: BrickButtonVariant.secondary,
            expand: true,
            onPressed: () => queue.retry(document.id, summary.failedPages),
          ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.documentRecognitionAgain,
          variant: BrickButtonVariant.quiet,
          expand: true,
          onPressed: busy ? null : () => _again(context, ref),
        ),
      ],
    );
  }

  Future<void> _again(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final facts = switch (await ref.read(
      documentFactsProvider(document.id).future,
    )) {
      Ok(:final value) => value,
      Err() => null,
    };
    if (facts == null || !context.mounted) return;
    final languages = await LanguageSheet.show(
      context,
      supported: facts.supportedLanguages,
      chosen: facts.languages,
    );
    if (languages == null || !context.mounted) return;
    final confirmed = await BrickConfirmSheet.show(
      context: context,
      title: l10n.documentRecognitionAgainTitle,
      message: l10n.documentRecognitionAgainMessage,
      confirmLabel: l10n.documentRecognitionAgain,
      cancelLabel: l10n.documentRenameCancel,
    );
    if (!confirmed) return;
    await ref
        .read(textQueueProvider.notifier)
        .readAgain(document.id, languages);
    ref.invalidate(documentFactsProvider(document.id));
  }
}
