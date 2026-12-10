import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/archive/presentation/archive_controller.dart';
import 'package:kora_scan/features/archive/presentation/archive_export_sheet.dart';
import 'package:kora_scan/features/archive/presentation/archive_panels.dart';
import 'package:kora_scan/features/archive/presentation/archive_text.dart';
import 'package:kora_scan/features/settings/presentation/settings_sections.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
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
    return KoraScaffold(
      title: l10n.settingsTitle,
      largeTitle: true,
      banner: failure == null
          ? null
          : KoraStatusBanner(
              message: l10n.archiveFailure(failure),
              tone: KoraTone.danger,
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
        ArchiveIdle() => SettingsSections(
          onExport: () => _export(context, ref),
          onImport: controller.choose,
        ),
      },
    );
  }
}
