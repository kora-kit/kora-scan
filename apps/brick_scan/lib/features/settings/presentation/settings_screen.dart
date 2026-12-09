import 'package:brick_scan/features/archive/presentation/archive_controller.dart';
import 'package:brick_scan/features/archive/presentation/archive_export_sheet.dart';
import 'package:brick_scan/features/archive/presentation/archive_panels.dart';
import 'package:brick_scan/features/archive/presentation/archive_text.dart';
import 'package:brick_scan/features/finder/presentation/finder_memory_item.dart';
import 'package:brick_scan/features/lock/presentation/lock_settings.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final scope = await ArchiveExportSheet.show(context);
    if (scope == null) return;
    await ref
        .read(archiveControllerProvider.notifier)
        .export(scope, l10n.archiveFileName);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final archive = ref.watch(archiveControllerProvider);
    final controller = ref.read(archiveControllerProvider.notifier);
    final failure = switch (archive) {
      ArchiveIdle(:final failure) => failure,
      _ => null,
    };
    return BrickScaffold(
      title: l10n.settingsTitle,
      banner: failure == null
          ? null
          : BrickStatusBanner(
              message: l10n.archiveFailure(failure),
              tone: BrickTone.danger,
              icon: Icons.error_outline,
            ),
      body: switch (archive) {
        ArchiveWorking() => ArchiveWorkingPanel(
          working: archive,
          onCancel: controller.cancel,
        ),
        ArchiveReview() => ArchiveReviewPanel(
          review: archive,
          onImport: controller.confirmImport,
          onDismiss: controller.dismiss,
        ),
        ArchiveExported(:final counts) => ArchiveDonePanel(
          message: l10n.archiveExported(counts.documents),
          onDone: controller.dismiss,
        ),
        ArchiveImported(:final report) => ArchiveDonePanel(
          message: l10n.archiveImported(report.documents, report.refused),
          onDone: controller.dismiss,
        ),
        ArchiveIdle() => ListView(
          children: [
            const LockSettings(),
            const FinderMemoryItem(),
            BrickListItem(
              icon: Icons.archive_outlined,
              title: l10n.archiveExportTitle,
              subtitle: l10n.archiveExportHint,
              onTap: () => _export(context, ref),
            ),
            BrickListItem(
              icon: Icons.unarchive_outlined,
              title: l10n.archiveImportTitle,
              subtitle: l10n.archiveImportHint,
              onTap: controller.choose,
            ),
          ],
        ),
      },
    );
  }
}
