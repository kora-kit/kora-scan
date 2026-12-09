import 'dart:async';

import 'package:brick_scan/features/combine/presentation/page_strip.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

enum _RowAction { up, down, remove }

class MergeOrderRow extends StatelessWidget {
  const new({
    required this.document,
    required this.index,
    required this.count,
    required this.onMove,
    required this.onRemove,
    super.key,
  });

  final ScanDocument document;
  final int index;
  final int count;
  final ValueChanged<int> onMove;
  final VoidCallback onRemove;

  bool get _first => index == 0;
  bool get _last => index == count - 1;

  void _moved(BuildContext context, int offset) {
    onMove(offset);
    final l10n = AppLocalizations.of(context);
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        l10n.exportMergeMoved(index + offset + 1, count),
        Directionality.of(context),
      ),
    );
  }

  Future<void> _menu(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final action = await BrickActionSheet.show<_RowAction>(
      context: context,
      title: document.title,
      actions: [
        if (!_first)
          BrickSheetAction(
            value: _RowAction.up,
            label: l10n.exportMoveUp,
            icon: Icons.arrow_upward_rounded,
          ),
        if (!_last)
          BrickSheetAction(
            value: _RowAction.down,
            label: l10n.exportMoveDown,
            icon: Icons.arrow_downward_rounded,
          ),
        BrickSheetAction(
          value: _RowAction.remove,
          label: l10n.exportMergeRemove(document.title),
          icon: Icons.remove_circle_outline_rounded,
          destructive: true,
        ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _RowAction.up:
        _moved(context, -1);
      case _RowAction.down:
        _moved(context, 1);
      case _RowAction.remove:
        onRemove();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.sm),
      child: Semantics(
        customSemanticsActions: {
          if (!_first)
            CustomSemanticsAction(label: l10n.exportMoveUp): () =>
                _moved(context, -1),
          if (!_last)
            CustomSemanticsAction(label: l10n.exportMoveDown): () =>
                _moved(context, 1),
          CustomSemanticsAction(label: l10n.exportMergeRemove(document.title)):
              onRemove,
        },
        child: BrickCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BrickSwipeActions(
                actions: [
                  BrickSwipeAction(
                    label: l10n.exportMergeRemove(document.title),
                    icon: Icons.remove_circle_outline_rounded,
                    tone: BrickSwipeTone.danger,
                    onPressed: onRemove,
                  ),
                ],
                child: _RowHeader(row: this, onMenu: () => _menu(context)),
              ),
              SizedBox(height: spacing.sm),
              PageStrip(
                documentId: document.id,
                title: document.title,
                pageCount: document.pageCount,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowHeader extends StatelessWidget {
  const new({required this.row, required this.onMenu});

  final MergeOrderRow row;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final document = row.document;
    return Row(
      children: [
        BrickBadge(
          label: l10n.exportMergePosition(row.index + 1),
          tone: BrickBadgeTone.info,
        ),
        SizedBox(width: tokens.spacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(document.title, style: tokens.typography.heading),
              Text(
                l10n.documentsPageCount(document.pageCount),
                style: tokens.typography.footnote.copyWith(
                  color: tokens.colors.muted,
                ),
              ),
            ],
          ),
        ),
        BrickIconButton(
          icon: Icons.more_horiz_rounded,
          label: l10n.exportMergeRowMenu(document.title),
          onPressed: onMenu,
        ),
        ReorderableDragStartListener(
          index: row.index,
          child: Semantics(
            label: l10n.exportMergeReorder(document.title),
            child: SizedBox.square(
              dimension: tokens.spacing.minTapTarget,
              child: Icon(
                Icons.drag_indicator_rounded,
                color: tokens.colors.muted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
