import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/presentation/capture_settings_sheet.dart';
import 'package:brick_scan/features/finder/presentation/finder_memory_item.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/lock/presentation/lock_settings.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/features/trash/presentation/trash_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
        BrickListSection(
          header: l10n.librarySettingsSecurity,
          children: const [LockSettings()],
        ),
        BrickListSection(
          children: [
            BrickListItem(
              icon: Icons.document_scanner_outlined,
              hue: BrickHue.cobalt,
              title: l10n.captureSettingsTitle,
              onTap: () => showCaptureSettings(context, torch: false),
            ),
          ],
        ),
        BrickListSection(
          header: l10n.librarySettingsText,
          children: [
            BrickSwitchItem(
              title: l10n.libraryReadAutomatically,
              subtitle: automatic
                  ? l10n.libraryReadAutomaticallyOn
                  : l10n.libraryReadAutomaticallyOff,
              icon: Icons.text_snippet_outlined,
              hue: BrickHue.green,
              value: automatic,
              onChanged: (on) =>
                  ref.read(readAutomaticallyProvider.notifier).set(on: on),
            ),
          ],
        ),
        BrickListSection(
          header: l10n.librarySettingsData,
          children: [
            BrickListItem(
              icon: Icons.delete_outline_rounded,
              hue: BrickHue.ember,
              title: l10n.libraryRecentlyDeleted,
              subtitle: l10n.libraryRecentlyDeletedDetail(keepDeletedDays),
              trailing: deleted == 0 ? null : BrickBadge(label: '$deleted'),
              onTap: () => context.push(AppRoutes.recentlyDeleted),
            ),
            BrickListItem(
              icon: Icons.archive_outlined,
              hue: BrickHue.violet,
              title: l10n.archiveExportTitle,
              subtitle: l10n.archiveExportHint,
              onTap: onExport,
            ),
            BrickListItem(
              icon: Icons.unarchive_outlined,
              hue: BrickHue.lagoon,
              title: l10n.archiveImportTitle,
              subtitle: l10n.archiveImportHint,
              onTap: onImport,
            ),
          ],
        ),
        BrickListSection(
          header: l10n.librarySettingsFinder,
          children: const [FinderMemoryItem()],
        ),
        BrickListSection(
          header: l10n.libraryAbout,
          children: [
            BrickListItem(
              icon: Icons.privacy_tip_outlined,
              hue: BrickHue.indigo,
              title: l10n.libraryPrivacyTitle,
              subtitle: l10n.libraryPrivacyOpen,
              onTap: () => context.push(AppRoutes.privacy),
            ),
            BrickListItem(
              icon: Icons.rate_review_outlined,
              hue: BrickHue.amber,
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
