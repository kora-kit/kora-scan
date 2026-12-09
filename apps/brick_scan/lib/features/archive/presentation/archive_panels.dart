import 'package:brick_scan/features/archive/presentation/archive_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class ArchiveWorkingPanel extends StatelessWidget {
  const new({required this.working, required this.onCancel, super.key});

  final ArchiveWorking working;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: BrickProgress(
        label: working.importing
            ? l10n.archiveImporting
            : l10n.archiveExporting,
        value: working.total == 0 ? null : working.done / working.total,
        cancelLabel: l10n.archiveStop,
        onCancel: onCancel,
        cancelling: working.cancelling,
      ),
    );
  }
}

class ArchiveReviewPanel extends StatelessWidget {
  const new({
    required this.review,
    required this.onImport,
    required this.onDismiss,
    super.key,
  });

  final ArchiveReview review;
  final VoidCallback onImport;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final counts = review.contents.counts;
    return ListView(
      padding: EdgeInsets.all(spacing.md),
      children: [
        BrickStatusBanner(
          message: l10n.archiveReviewMessage(
            counts.documents,
            counts.pages,
            counts.folders,
            review.contents.created.toLocal(),
            review.contents.writer,
          ),
          icon: Icons.inventory_2_outlined,
        ),
        SizedBox(height: spacing.md),
        BrickButton(
          label: l10n.archiveImportAction,
          icon: Icons.unarchive_outlined,
          expand: true,
          onPressed: onImport,
        ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.archiveNotNow,
          variant: BrickButtonVariant.secondary,
          expand: true,
          onPressed: onDismiss,
        ),
      ],
    );
  }
}

class ArchiveDonePanel extends StatelessWidget {
  const new({required this.message, required this.onDone, super.key});

  final String message;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickEmptyState(
      icon: Icons.check_circle_outline,
      title: message,
      action: BrickButton(label: l10n.archiveDone, onPressed: onDone),
    );
  }
}
