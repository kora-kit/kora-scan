import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/documents/presentation/default_title.dart';
import 'package:kora_scan/features/documents/presentation/document_failure_text.dart';
import 'package:kora_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:kora_scan/features/finder/presentation/finder_controller.dart';
import 'package:kora_scan/features/finder/presentation/finder_results.dart';
import 'package:kora_scan/features/finder/presentation/finder_search_panel.dart';
import 'package:kora_scan/features/finder/presentation/finder_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class FinderScreen extends ConsumerWidget {
  const new({required this.folderId, super.key});

  final String? folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = finderControllerProvider(folderId);
    final finder = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final failure = finder.failure;
    final importFailure = finder.importFailure;
    final picked = finder.selected.length;
    return KoraScaffold(
      title: l10n.finderTitle,
      largeTitle: true,
      banner: importFailure != null
          ? KoraStatusBanner(
              message: l10n.documentFailure(importFailure),
              tone: KoraTone.danger,
              icon: Icons.error_outline,
            )
          : failure != null
          ? KoraStatusBanner(
              message: l10n.finderFailure(failure),
              tone: KoraTone.danger,
              icon: Icons.error_outline,
            )
          : null,
      primaryAction: finder.stage == FinderStage.ready && picked > 0
          ? KoraButton(
              label: l10n.finderImport(picked),
              icon: Icons.download_done_outlined,
              expand: true,
              loading: finder.importing,
              onPressed: finder.busy
                  ? null
                  : () => controller.import(l10n.defaultTitle),
            )
          : null,
      body: switch (finder.stage) {
        FinderStage.loading => const Center(child: KoraProgress(label: '')),
        FinderStage.intro => KoraEmptyState(
          icon: Icons.image_search_outlined,
          title: l10n.finderIntroTitle,
          message: l10n.finderIntroMessage,
          action: _Choices(
            first: l10n.finderIntroContinue,
            onFirst: controller.begin,
            second: l10n.finderIntroCancel,
            onSecond: () => Navigator.of(context).maybePop(),
          ),
        ),
        FinderStage.denied => KoraEmptyState(
          icon: Icons.no_photography_outlined,
          title: l10n.finderDeniedTitle,
          message: l10n.finderDeniedMessage,
          action: _Choices(
            first: l10n.finderPickPhotos,
            onFirst: () async {
              await ref
                  .read(folderDocumentsControllerProvider(folderId).notifier)
                  .importImages(l10n.defaultTitle);
              if (context.mounted) await Navigator.of(context).maybePop();
            },
            second: l10n.finderOpenSettings,
            onSecond: controller.openSettings,
          ),
        ),
        FinderStage.ready => ListView(
          children: [
            FinderSearchPanel(folderId: folderId),
            if (picked > 0) ...[
              KoraSwitchItem(
                title: l10n.finderTogether,
                subtitle: l10n.finderTogetherHint,
                icon: Icons.layers_outlined,
                value: finder.together,
                onChanged: finder.importing
                    ? null
                    : (value) => controller.setTogether(together: value),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: KoraButton(
                  label: l10n.finderDismiss,
                  icon: Icons.visibility_off_outlined,
                  variant: KoraButtonVariant.quiet,
                  onPressed: finder.importing ? null : controller.dismiss,
                ),
              ),
            ],
            FinderResults(
              results: finder.results,
              selected: finder.selected,
              onToggle: controller.toggle,
            ),
          ],
        ),
      },
    );
  }
}

class _Choices extends StatelessWidget {
  const new({
    required this.first,
    required this.onFirst,
    required this.second,
    required this.onSecond,
  });

  final String first;
  final VoidCallback onFirst;
  final String second;
  final VoidCallback onSecond;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KoraButton(label: first, onPressed: onFirst),
        SizedBox(height: context.kora.spacing.xs),
        KoraButton(
          label: second,
          variant: KoraButtonVariant.quiet,
          onPressed: onSecond,
        ),
      ],
    );
  }
}
