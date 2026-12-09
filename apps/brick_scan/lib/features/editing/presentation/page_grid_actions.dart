import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/domain/page_order.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/editing/presentation/move_to_sheet.dart';
import 'package:brick_scan/features/editing/presentation/page_tools.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final class PageGridActions {
  const new({
    required this.context,
    required this.ref,
    required this.documentId,
    required this.pages,
    required this.chosen,
    required this.onDeleted,
  });

  final BuildContext context;
  final WidgetRef ref;
  final String documentId;
  final List<ScanPage> pages;
  final Set<String> chosen;
  final VoidCallback onDeleted;

  List<String> get _order => [for (final page in pages) page.id];

  List<String> get _chosenIds => [
    for (final id in _order)
      if (chosen.contains(id)) id,
  ];

  bool get canMoveEarlier =>
      chosen.isNotEmpty && !chosen.contains(_order.firstOrNull);

  bool get canMoveLater =>
      chosen.isNotEmpty && !chosen.contains(_order.lastOrNull);

  bool get hasChoice => chosen.isNotEmpty;

  Future<void> _reorder(List<String> after) async {
    final before = _order;
    if (listEquals(before, after)) return;
    await ref
        .read(editHistoryProvider(documentId).notifier)
        .apply(OrderEdit(before: before, after: after, moved: _chosenIds));
  }

  Future<void> moveEarlier() => _reorder(movedBy(_order, chosen, -1));

  Future<void> moveLater() => _reorder(movedBy(_order, chosen, 1));

  Future<void> moveTo() async {
    final position = await MoveToSheet.show(context, pageCount: pages.length);
    if (position == null) return;
    await _reorder(movedTo(_order, chosen, position));
  }

  Future<void> turn() =>
      PageTools.rotate(ref, documentId: documentId, pageIds: _chosenIds);

  Future<void> chooseTurn() => PageTools.chooseTurn(
    context,
    ref,
    documentId: documentId,
    pageIds: _chosenIds,
  );

  Future<void> delete() async {
    final deleted = await PageTools.delete(
      context,
      ref,
      documentId: documentId,
      pages: [
        for (final page in pages)
          if (chosen.contains(page.id)) page,
      ],
      pageCount: pages.length,
    );
    if (deleted) onDeleted();
  }
}
