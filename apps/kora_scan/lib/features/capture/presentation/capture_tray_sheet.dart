import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/capture/presentation/capture_controller.dart';
import 'package:kora_scan/features/capture/presentation/capture_preview.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<int?> showCaptureTray(BuildContext context, CaptureTarget target) =>
    KoraBottomSheet.show<int>(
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
    final spacing = context.kora.spacing;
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
            KoraStat(
              label: l10n.captureTrayPagesStat,
              value: '${capture.pageCount}',
            ),
            if (capture.documentCount > 0)
              KoraStat(
                label: l10n.captureTrayDocumentsStat,
                value: '${capture.documentCount}',
              ),
          ],
        ),
        SizedBox(height: spacing.sm),
        if (capture.removed != null)
          KoraStatusBanner(
            message: l10n.captureRemoved,
            action: KoraButton(
              label: l10n.captureUndoRemove,
              icon: Icons.undo_rounded,
              variant: KoraButtonVariant.outline,
              size: KoraButtonSize.small,
              onPressed: () => unawaited(controller.undoRemove()),
            ),
          ),
        if (indexed.isEmpty)
          KoraEmptyState(
            icon: Icons.photo_library_outlined,
            title: l10n.captureTrayEmpty,
            message: l10n.captureTrayEmptyMessage,
          )
        else
          KoraTileGrid<(int, TrayItem)>(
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
    return KoraMediaTile(
      placeholderIcon: Icons.description_outlined,
      image: switch (preview) {
        AsyncData(value: Ok(:final value)) => MemoryImage(value),
        _ => null,
      },
      badges: [
        if (item case MadeItem())
          KoraBadge(
            label: l10n.captureTrayMade,
            icon: Icons.check_rounded,
            tone: KoraBadgeTone.success,
          ),
        if (item case PendingItem(facing: true))
          KoraBadge(label: l10n.captureTrayFacing, icon: Icons.menu_book),
      ],
    );
  }
}
