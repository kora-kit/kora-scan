import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/capture/presentation/capture_settings_sheet.dart';
import 'package:kora_scan/features/finder/presentation/finder_memory_item.dart';
import 'package:kora_scan/features/library/presentation/library_controllers.dart';
import 'package:kora_scan/features/lock/presentation/lock_settings.dart';
import 'package:kora_scan/features/trash/domain/deleted_scan.dart';
import 'package:kora_scan/features/trash/presentation/trash_controller.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class SettingsSections extends ConsumerWidget {
  const new({required this.onExport, required this.onImport, super.key});

  final VoidCallback onExport;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final automatic = ref.watch(readAutomaticallyProvider).value ?? true;
    final deleted = switch (ref.watch(trashControllerProvider)) {
      AsyncData(value: Ok(:final value)) => value.length,
      _ => 0,
    };
    return ListView(
      children: [
        KoraListSection(
          header: l10n.librarySettingsSecurity,
          children: const [LockSettings()],
        ),
        KoraListSection(
          children: [
            KoraListItem(
              icon: Icons.document_scanner_outlined,
              hue: KoraHue.cobalt,
              title: l10n.captureSettingsTitle,
              onTap: () => showCaptureSettings(context, torch: false),
            ),
          ],
        ),
        KoraListSection(
          header: l10n.librarySettingsText,
          children: [
            KoraSwitchItem(
              title: l10n.libraryReadAutomatically,
              subtitle: automatic
                  ? l10n.libraryReadAutomaticallyOn
                  : l10n.libraryReadAutomaticallyOff,
              icon: Icons.text_snippet_outlined,
              hue: KoraHue.green,
              value: automatic,
              onChanged: (on) =>
                  ref.read(readAutomaticallyProvider.notifier).set(on: on),
            ),
          ],
        ),
        KoraListSection(
          header: l10n.librarySettingsData,
          children: [
            KoraListItem(
              icon: Icons.delete_outline_rounded,
              hue: KoraHue.ember,
              title: l10n.libraryRecentlyDeleted,
              subtitle: l10n.libraryRecentlyDeletedDetail(keepDeletedDays),
              trailing: deleted == 0 ? null : KoraBadge(label: '$deleted'),
              onTap: () => context.push(AppRoutes.recentlyDeleted),
            ),
            KoraListItem(
              icon: Icons.archive_outlined,
              hue: KoraHue.violet,
              title: l10n.archiveExportTitle,
              subtitle: l10n.archiveExportHint,
              onTap: onExport,
            ),
            KoraListItem(
              icon: Icons.unarchive_outlined,
              hue: KoraHue.lagoon,
              title: l10n.archiveImportTitle,
              subtitle: l10n.archiveImportHint,
              onTap: onImport,
            ),
          ],
        ),
        KoraListSection(
          header: l10n.librarySettingsFinder,
          children: const [FinderMemoryItem()],
        ),
        KoraListSection(
          header: l10n.libraryAbout,
          children: [
            KoraListItem(
              icon: Icons.privacy_tip_outlined,
              hue: KoraHue.indigo,
              title: l10n.libraryPrivacyTitle,
              subtitle: l10n.libraryPrivacyOpen,
              onTap: () => context.push(AppRoutes.privacy),
            ),
            KoraListItem(
              icon: Icons.rate_review_outlined,
              hue: KoraHue.amber,
              title: l10n.feedbackTitle,
              subtitle: l10n.feedbackRowHint,
              onTap: () => context.push(AppRoutes.feedback),
            ),
          ],
        ),
      ],
    );
  }
}
