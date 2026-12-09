import 'package:brick_scan/features/finder/domain/found_photo.dart';
import 'package:brick_scan/features/finder/presentation/finder_controller.dart';
import 'package:brick_scan/features/finder/presentation/finder_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FinderSearchPanel extends ConsumerWidget {
  const new({required this.folderId, super.key});

  final String? folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = finderControllerProvider(folderId);
    final finder = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final spacing = context.brick.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (finder.access == PhotoAccess.limited) ...[
          BrickStatusBanner(
            message: l10n.finderLimitedNote,
            icon: Icons.photo_library_outlined,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BrickButton(
              label: l10n.finderChangeShared,
              icon: Icons.tune,
              variant: BrickButtonVariant.quiet,
              onPressed: finder.busy ? null : controller.changeSelection,
            ),
          ),
        ],
        Semantics(
          container: true,
          label: l10n.finderWindowLabel,
          child: Wrap(
            spacing: spacing.xs,
            runSpacing: spacing.xs,
            children: [
              for (final window in FinderWindow.values)
                BrickChip(
                  label: l10n.finderWindow(window),
                  selected: finder.window == window,
                  onTap: finder.busy
                      ? null
                      : () => controller.useWindow(window),
                ),
            ],
          ),
        ),
        SizedBox(height: spacing.sm),
        if (finder.searching)
          BrickProgress(
            label: l10n.finderProgress(finder.checked, finder.total),
            value: finder.total == 0 ? null : finder.checked / finder.total,
            cancelLabel: l10n.finderStop,
            onCancel: controller.stop,
          )
        else
          _Idle(folderId: folderId),
        if (finder.skipped > 0)
          Padding(
            padding: EdgeInsets.only(top: spacing.sm),
            child: BrickStatusBanner(
              message: l10n.finderSkipped(finder.skipped),
              tone: BrickTone.warning,
              icon: Icons.cloud_off_outlined,
            ),
          ),
        if (finder.imported > 0)
          Padding(
            padding: EdgeInsets.only(top: spacing.sm),
            child: BrickStatusBanner(
              message: l10n.finderImported(finder.imported),
              tone: BrickTone.success,
              icon: Icons.check_circle_outline,
            ),
          ),
      ],
    );
  }
}

class _Idle extends ConsumerWidget {
  const new({required this.folderId});

  final String? folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = finderControllerProvider(folderId);
    final finder = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final spacing = context.brick.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(
          message: !finder.started
              ? l10n.finderHint
              : finder.finished
              ? l10n.finderFinished(finder.results.length)
              : l10n.finderProgress(finder.checked, finder.total),
          icon: finder.finished
              ? Icons.check_circle_outline
              : Icons.info_outline,
        ),
        SizedBox(height: spacing.sm),
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.xs,
          children: [
            if (!finder.finished)
              BrickButton(
                label: finder.started ? l10n.finderResume : l10n.finderStart,
                icon: Icons.image_search_outlined,
                onPressed: finder.importing ? null : controller.search,
              ),
            if (finder.started)
              BrickButton(
                label: l10n.finderAfresh,
                icon: Icons.restart_alt,
                variant: BrickButtonVariant.quiet,
                onPressed: finder.importing
                    ? null
                    : () => controller.search(afresh: true),
              ),
          ],
        ),
      ],
    );
  }
}
