import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/codes/presentation/codes_sheet.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/domain/page_order.dart';
import 'package:brick_scan/features/editing/presentation/adjust_sheet.dart';
import 'package:brick_scan/features/editing/presentation/document_pages.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/editing/presentation/looks_sheet.dart';
import 'package:brick_scan/features/editing/presentation/page_size_sheet.dart';
import 'package:brick_scan/features/editing/presentation/page_tool.dart';
import 'package:brick_scan/features/editing/presentation/page_tools.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

abstract final class PageToolsMenu {
  static Future<void> show(
    BuildContext context,
    WidgetRef ref, {
    required String documentId,
    required ScanPage page,
    required int pageCount,
    bool offerArrange = true,
  }) async {
    final l10n = AppLocalizations.of(context);
    final tool = await BrickActionSheet.show<PageTool>(
      context: context,
      title: l10n.pageLabel(page.position + 1),
      message: page.fromPdf ? l10n.editingPdfNote : null,
      cancelLabel: l10n.editingCancel,
      actions: [
        for (final tool in PageTool.values)
          if (toolListed(tool, page, pageCount) &&
              (offerArrange || tool != PageTool.arrange))
            BrickSheetAction(
              value: tool,
              label: l10n.toolLabel(tool, page),
              icon: toolIcon(tool),
              destructive: tool == PageTool.delete,
            ),
      ],
    );
    if (tool == null || !context.mounted) return;
    await open(context, ref, tool, documentId: documentId, page: page);
  }

  static Future<void> open(
    BuildContext context,
    WidgetRef ref,
    PageTool tool, {
    required String documentId,
    required ScanPage page,
  }) async {
    final state = toolState(tool, page);
    if (state is! ToolReady) {
      BrickToast.show(
        context,
        message: AppLocalizations.of(context).toolReason(state),
        icon: Icons.info_outline,
      );
      return;
    }
    final id = page.id;
    switch (tool) {
      case PageTool.corners:
        await context.push(AppRoutes.cornersPath(documentId, id));
      case PageTool.backCorners:
        await context.push(AppRoutes.backCornersPath(documentId, id));
      case PageTool.look:
        await LooksSheet.show(context, documentId: documentId, pageId: id);
      case PageTool.size:
        await PageSizeSheet.show(context, documentId: documentId, pageId: id);
      case PageTool.turnRight || PageTool.turnLeft:
        await PageTools.rotate(
          ref,
          documentId: documentId,
          pageIds: [id],
          quarterTurns: tool == PageTool.turnRight ? 1 : 3,
        );
      case PageTool.split:
        await context.push(AppRoutes.facingSplitPath(documentId, id));
      case PageTool.erase:
        await context.push(AppRoutes.erasePath(documentId, id));
      case PageTool.flatten:
        if (page.flattened) {
          await PageTools.flattenOff(ref, documentId: documentId, pageId: id);
        } else {
          await context.push(AppRoutes.flattenPath(documentId, id));
        }
      case PageTool.markup:
        await context.push(AppRoutes.markupPath(documentId, id));
      case PageTool.codes:
        await showPageCodes(context, id);
      case PageTool.earlier || PageTool.later:
        final order = pageOrder(ref, documentId);
        await ref
            .read(editHistoryProvider(documentId).notifier)
            .apply(
              OrderEdit(
                before: order,
                after: movedBy(order, {id}, tool == PageTool.earlier ? -1 : 1),
                moved: [id],
              ),
            );
      case PageTool.arrange:
        await context.push(AppRoutes.pagesPath(documentId));
      case PageTool.delete:
        await PageTools.delete(
          context,
          ref,
          documentId: documentId,
          pages: [page],
          pageCount: pageOrder(ref, documentId).length,
        );
      case PageTool.trim:
        await context.push(AppRoutes.trimPath(documentId, id));
      case PageTool.brightness:
        await AdjustSheet.show(context, documentId: documentId, pageId: id);
    }
  }
}
