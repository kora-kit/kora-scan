import 'dart:async';

import 'package:brick_scan/features/combine/presentation/merge_sheet.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/library/presentation/delete_documents.dart';
import 'package:brick_scan/features/library/presentation/library_actions.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/move_documents_sheet.dart';
import 'package:brick_scan/features/photo_save/presentation/documents_to_photos_sheet.dart';
import 'package:brick_scan/features/print/presentation/print_many_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum SelectionTool {
  share,
  print,
  photos,
  merge,
  move,
  pin,
  selectAll,
  selectNone,
  delete,
}

Future<void> showSelectionMenu(
  BuildContext context,
  WidgetRef ref,
  List<ScanDocument> documents, {
  required List<String> visibleIds,
}) async {
  unawaited(BrickHaptics.selection());
  final l10n = AppLocalizations.of(context);
  final chosen = {for (final document in documents) document.id};
  final tool = await BrickBottomSheet.show<SelectionTool>(
    context: context,
    title: l10n.exportDocumentsTitle(documents.length),
    grouped: true,
    closeLabel: l10n.libraryCancel,
    builder: (_) => _SelectionMenu(
      documents: documents,
      allChosen: visibleIds.every(chosen.contains),
    ),
  );
  if (tool == null || !context.mounted) return;
  final selection = ref.read(librarySelectionProvider.notifier);
  switch (tool) {
    case SelectionTool.share:
      await ExportSheet.showMany(context, documents);
    case SelectionTool.print:
      await PrintManySheet.show(context, documents);
    case SelectionTool.photos:
      await DocumentsToPhotosSheet.show(context, documents);
    case SelectionTool.merge:
      await MergeSheet.showMany(context, [
        for (final document in documents) document.id,
      ]);
    case SelectionTool.move:
      await showMoveDocuments(context, documents);
    case SelectionTool.pin:
      await ref
          .read(libraryActionsProvider.notifier)
          .pin(documents, pinned: !_allPinned(documents));
    case SelectionTool.selectAll:
      selection.choose({...chosen, ...visibleIds});
    case SelectionTool.selectNone:
      selection.choose(const []);
    case SelectionTool.delete:
      await confirmDeleteDocuments(context, ref, documents);
  }
}

bool _allPinned(List<ScanDocument> documents) =>
    documents.every((document) => document.pinnedAt != null);

class _SelectionMenu extends StatelessWidget {
  const new({required this.documents, required this.allChosen});

  final List<ScanDocument> documents;
  final bool allChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = documents.length;
    final pages = l10n.libraryPages(
      documents.fold(0, (sum, document) => sum + document.pageCount),
    );
    final unpin = _allPinned(documents);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickListSection(
          header: l10n.selectionGroupSend,
          children: [
            _ToolRow(
              tool: SelectionTool.share,
              title: l10n.selectionShareTogether,
              icon: Icons.ios_share_rounded,
              hue: BrickHue.cobalt,
            ),
            _ToolRow(
              tool: SelectionTool.print,
              title: l10n.selectionPrintAll,
              subtitle: l10n.selectionPrintAllNote,
              icon: Icons.print_outlined,
              hue: BrickHue.amber,
            ),
            _ToolRow(
              tool: SelectionTool.photos,
              title: l10n.selectionPhotos,
              subtitle: l10n.selectionPhotosNote(pages),
              icon: Icons.add_photo_alternate_outlined,
              hue: BrickHue.green,
            ),
          ],
        ),
        BrickListSection(
          header: l10n.selectionGroupCombine,
          children: [
            _ToolRow(
              tool: SelectionTool.merge,
              title: l10n.selectionMergeInto,
              subtitle: l10n.selectionMergeNote(count, pages),
              icon: Icons.merge_type_rounded,
              hue: BrickHue.lagoon,
            ),
          ],
        ),
        BrickListSection(
          header: l10n.selectionGroupOrganise,
          children: [
            _ToolRow(
              tool: SelectionTool.move,
              title: l10n.libraryMove,
              icon: Icons.drive_file_move_outline,
              hue: BrickHue.lagoon,
            ),
            _ToolRow(
              tool: SelectionTool.pin,
              title: unpin ? l10n.libraryUnpin : l10n.libraryPin,
              icon: unpin ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              hue: BrickHue.amber,
            ),
            _ToolRow(
              tool: allChosen
                  ? SelectionTool.selectNone
                  : SelectionTool.selectAll,
              title: allChosen ? l10n.librarySelectNone : l10n.librarySelectAll,
              icon: allChosen
                  ? Icons.remove_done_rounded
                  : Icons.done_all_rounded,
              hue: BrickHue.violet,
            ),
            _ToolRow(
              tool: SelectionTool.delete,
              title: l10n.libraryDeleteCount(count),
              icon: Icons.delete_outline_rounded,
              hue: BrickHue.ember,
              destructive: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _ToolRow extends StatelessWidget {
  const new({
    required this.tool,
    required this.title,
    required this.icon,
    required this.hue,
    this.subtitle,
    this.destructive = false,
  });

  final SelectionTool tool;
  final String title;
  final String? subtitle;
  final IconData icon;
  final BrickHue hue;
  final bool destructive;

  @override
  Widget build(BuildContext context) => BrickListItem(
    title: title,
    subtitle: subtitle,
    icon: icon,
    hue: hue,
    destructive: destructive,
    showChevron: false,
    onTap: () => Navigator.of(context).pop(tool),
  );
}
