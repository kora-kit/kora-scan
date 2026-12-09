import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:brick_scan/features/text/presentation/text_status_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class TextStatusStrip extends ConsumerWidget {
  const new({required this.documentId, super.key});

  final String documentId;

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
    final queue = ref.read(textQueueProvider.notifier);
    final pages = l10n.textPagesRead(summary.done, summary.total);
    if (run != null) {
      return Padding(
        padding: EdgeInsets.all(context.brick.spacing.md),
        child: BrickProgress(
          label: l10n.textReading,
          value: run.total == 0 ? null : run.done / run.total,
          detail: pages,
          cancelLabel: l10n.textStop,
          onCancel: () => queue.stop(documentId),
        ),
      );
    }
    return switch (summary.stage) {
      TextStage.done => BrickStatusBanner(
        message: l10n.textDone,
        tone: BrickTone.success,
        icon: Icons.manage_search,
      ),
      TextStage.reading || TextStage.waiting => BrickStatusBanner(
        message: l10n.textWaiting,
        icon: Icons.hourglass_empty,
        action: _StripAction(
          label: l10n.textStop,
          onPressed: () => queue.stop(documentId),
        ),
      ),
      TextStage.stopped => BrickStatusBanner(
        message: l10n.textStopped(pages),
        icon: Icons.pause_circle_outline,
        action: _StripAction(
          label: l10n.textResume,
          onPressed: () => queue.read(documentId),
        ),
      ),
      TextStage.failed => BrickStatusBanner(
        message: l10n.textFailed(summary.failed),
        tone: BrickTone.warning,
        icon: Icons.warning_amber_outlined,
        action: _StripAction(
          label: l10n.textRetry,
          onPressed: () => queue.retry(documentId, summary.failedPages),
        ),
      ),
      TextStage.none => BrickStatusBanner(
        message: l10n.textNotRead,
        icon: Icons.text_snippet_outlined,
        action: _StripAction(
          label: l10n.textRead,
          onPressed: () => queue.read(documentId),
        ),
      ),
    };
  }
}

class _StripAction extends StatelessWidget {
  const new({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => BrickButton(
    label: label,
    variant: BrickButtonVariant.quiet,
    onPressed: onPressed,
  );
}
