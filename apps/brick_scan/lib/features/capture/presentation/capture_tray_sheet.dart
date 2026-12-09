import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_preview.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<int?> showCaptureTray(BuildContext context, CaptureTarget target) =>
    BrickBottomSheet.show<int>(
      context: context,
      title: AppLocalizations.of(context).captureTrayTitle,
      closeLabel: AppLocalizations.of(context).captureClose,
      builder: (_) => _TraySheet(target: target),
    );

class _TraySheet extends ConsumerWidget {
  const new({required this.target});

  final CaptureTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final capture = ref.watch(captureControllerProvider(target));
    final controller = ref.read(captureControllerProvider(target).notifier);
    final indexed = [...capture.items.indexed];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.xs,
          children: [
            BrickStat(
              label: l10n.captureTrayPagesStat,
              value: '${capture.pageCount}',
            ),
            if (capture.documentCount > 0)
              BrickStat(
                label: l10n.captureTrayDocumentsStat,
                value: '${capture.documentCount}',
              ),
          ],
        ),
        SizedBox(height: spacing.sm),
        if (capture.removed != null)
          BrickStatusBanner(
            message: l10n.captureRemoved,
            action: BrickButton(
              label: l10n.captureUndoRemove,
              icon: Icons.undo_rounded,
              variant: BrickButtonVariant.outline,
              size: BrickButtonSize.small,
              onPressed: () => unawaited(controller.undoRemove()),
            ),
          ),
        if (indexed.isEmpty)
          BrickEmptyState(
            icon: Icons.photo_library_outlined,
            title: l10n.captureTrayEmpty,
            message: l10n.captureTrayEmptyMessage,
          )
        else
          BrickTileGrid<(int, TrayItem)>(
            items: indexed,
            shrinkWrap: true,
            aspectRatio: 3 / 4,
            keyOf: (entry) => entry.$2.page.fileId,
            labelOf: (entry) => l10n.captureTrayItem(entry.$1 + 1),
            tileBuilder: (context, entry) => _TrayTile(item: entry.$2),
            onOpen: (entry) => Navigator.of(context).pop(entry.$1),
          ),
      ],
    );
  }
}

class _TrayTile extends ConsumerWidget {
  const new({required this.item});

  final TrayItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final preview = ref.watch(switch (item) {
      PendingItem(:final page) => capturePreviewProvider(page.fileId),
      MadeItem(:final documentId) => madeDocumentPreviewProvider(documentId),
    });
    return BrickMediaTile(
      placeholderIcon: Icons.description_outlined,
      image: switch (preview) {
        AsyncData(value: Ok(:final value)) => MemoryImage(value),
        _ => null,
      },
      badges: [
        if (item case MadeItem())
          BrickBadge(
            label: l10n.captureTrayMade,
            icon: Icons.check_rounded,
            tone: BrickBadgeTone.success,
          ),
        if (item case PendingItem(facing: true))
          BrickBadge(label: l10n.captureTrayFacing, icon: Icons.menu_book),
      ],
    );
  }
}
