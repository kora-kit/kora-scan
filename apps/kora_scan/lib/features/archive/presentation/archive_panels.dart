import 'package:kora_scan/features/archive/presentation/archive_controller.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class ArchiveWorkingPanel extends StatelessWidget {
  const new({required this.working, required this.onCancel, super.key});

  final ArchiveWorking working;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: KoraProgress(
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
    final spacing = context.kora.spacing;
    final counts = review.contents.counts;
    return ListView(
      padding: EdgeInsets.all(spacing.md),
      children: [
        KoraStatusBanner(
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
        KoraButton(
          label: l10n.archiveImportAction,
          icon: Icons.unarchive_outlined,
          expand: true,
          onPressed: onImport,
        ),
        SizedBox(height: spacing.sm),
        KoraButton(
          label: l10n.archiveNotNow,
          variant: KoraButtonVariant.secondary,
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
    return KoraEmptyState(
      icon: Icons.check_circle_outline,
      title: message,
      action: KoraButton(label: l10n.archiveDone, onPressed: onDone),
    );
  }
}
