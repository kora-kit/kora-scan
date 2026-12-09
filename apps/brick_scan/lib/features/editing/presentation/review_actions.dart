import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/editing/presentation/looks_sheet.dart';
import 'package:brick_scan/features/editing/presentation/page_tools.dart';
import 'package:brick_scan/features/editing/presentation/page_tools_menu.dart';
import 'package:brick_scan/features/editing/presentation/review_toolbar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final class ReviewActions {
  const new({
    required this.context,
    required this.ref,
    required this.documentId,
    required this.pages,
  });

  final BuildContext context;
  final WidgetRef ref;
  final String documentId;
  final List<ScanPage> pages;

  Future<void> more(ScanPage page) => PageToolsMenu.show(
    context,
    ref,
    documentId: documentId,
    page: page,
    pageCount: pages.length,
  );

  Future<void> move(int from, int to) async {
    if (from == to || to < 0 || to >= pages.length) return;
    final before = [for (final page in pages) page.id];
    final after = [...before];
    final id = after.removeAt(from);
    after.insert(to, id);
    await ref
        .read(editHistoryProvider(documentId).notifier)
        .apply(OrderEdit(before: before, after: after, moved: [id]));
  }

  Future<void> run(StudioAction action, ScanPage page) async {
    switch (action) {
      case StudioAction.crop:
        await context.push(AppRoutes.cornersPath(documentId, page.id));
      case StudioAction.look:
        await LooksSheet.show(context, documentId: documentId, pageId: page.id);
      case StudioAction.turn || StudioAction.turnLeft:
        await PageTools.rotate(
          ref,
          documentId: documentId,
          pageIds: [page.id],
          quarterTurns: action == StudioAction.turn ? 1 : 3,
        );
      case StudioAction.turnChoice:
        await PageTools.chooseTurn(
          context,
          ref,
          documentId: documentId,
          pageIds: [page.id],
        );
      case StudioAction.delete:
        await PageTools.delete(
          context,
          ref,
          documentId: documentId,
          pages: [page],
          pageCount: pages.length,
        );
      case StudioAction.more:
        await more(page);
    }
  }
}
