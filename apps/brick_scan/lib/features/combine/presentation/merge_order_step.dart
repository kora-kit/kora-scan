import 'package:brick_scan/features/combine/presentation/merge_order_row.dart';
import 'package:brick_scan/features/combine/presentation/merge_result_strip.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

typedef MergeRemoved = ({String id, String title, int index});

class MergeOrderStep extends StatelessWidget {
  const new({
    required this.documents,
    required this.title,
    required this.titleError,
    required this.folderName,
    required this.removed,
    required this.onReorder,
    required this.onMove,
    required this.onRemove,
    required this.onUndo,
    required this.onAddMore,
    required this.onFolder,
    super.key,
  });

  final List<ScanDocument> documents;
  final TextEditingController title;
  final String? titleError;
  final String folderName;
  final MergeRemoved? removed;
  final ReorderCallback onReorder;
  final void Function(String id, int offset) onMove;
  final ValueChanged<ScanDocument> onRemove;
  final VoidCallback onUndo;
  final VoidCallback onAddMore;
  final VoidCallback onFolder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final removed = this.removed;
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.page,
        vertical: spacing.sm,
      ),
      children: [
        MergeResultStrip(documents: documents),
        SizedBox(height: spacing.md),
        if (removed != null)
          BrickStatusBanner(
            message: l10n.exportMergeRemoved(removed.title),
            action: BrickButton(
              label: l10n.exportUndo,
              size: BrickButtonSize.small,
              variant: BrickButtonVariant.quiet,
              onPressed: onUndo,
            ),
          ),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: onReorder,
          children: [
            for (final (index, document) in documents.indexed)
              MergeOrderRow(
                key: ValueKey(document.id),
                document: document,
                index: index,
                count: documents.length,
                onMove: (offset) => onMove(document.id, offset),
                onRemove: () => onRemove(document),
              ),
          ],
        ),
        BrickButton(
          label: l10n.exportMergeAddMore,
          icon: Icons.add_rounded,
          variant: BrickButtonVariant.secondary,
          onPressed: onAddMore,
        ),
        SizedBox(height: spacing.lg),
        BrickInput(
          label: l10n.exportMergeTitleLabel,
          controller: title,
          errorText: titleError,
          textInputAction: TextInputAction.done,
        ),
        SizedBox(height: spacing.md),
        BrickListSection(
          children: [
            BrickListItem(
              title: l10n.exportMergeFolder,
              value: folderName,
              icon: Icons.folder_outlined,
              onTap: onFolder,
            ),
          ],
        ),
      ],
    );
  }
}
