import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/codes/presentation/codes_sheet.dart';
import 'package:brick_scan/features/document_view/domain/page_tool.dart';
import 'package:brick_scan/features/document_view/presentation/document_undo.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/editing/presentation/adjust_sheet.dart';
import 'package:brick_scan/features/editing/presentation/crop_choice.dart';
import 'package:brick_scan/features/editing/presentation/page_tools.dart';
import 'package:brick_scan/features/editing/presentation/page_tools_menu.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Future<void> openPageTools(
  BuildContext context,
  WidgetRef ref, {
  required String documentId,
  required ScanPage page,
  required int pageCount,
}) => PageToolsMenu.show(
  context,
  ref,
  documentId: documentId,
  page: page,
  pageCount: pageCount,
);

Future<PageLook?> openLooks(
  BuildContext context,
  WidgetRef ref, {
  required String documentId,
  required ScanPage page,
}) async {
  final l10n = AppLocalizations.of(context);
  final look = await BrickActionSheet.show<PageLook>(
    context: context,
    title: l10n.pageLookTitle,
    actions: [
      for (final look in PageLook.values)
        BrickSheetAction(
          value: look,
          label: l10n.pageLook(look),
          icon: look == page.look ? Icons.check : null,
        ),
    ],
  );
  if (look == null || look == page.look) return null;
  await ref
      .read(documentControllerProvider(documentId).notifier)
      .setLook(page.id, look);
  return look;
}

Future<void> rotatePage(
  WidgetRef ref, {
  required String documentId,
  required String pageId,
  required int quarterTurns,
}) async {
  await PageTools.rotate(
    ref,
    documentId: documentId,
    pageIds: [pageId],
    quarterTurns: quarterTurns % 4,
  );
}

Future<void> openReview(
  BuildContext context, {
  required String documentId,
  String? pageId,
}) => context.push(AppRoutes.reviewLocation(documentId, pageId: pageId));

Future<void> runPageTool(
  BuildContext context,
  WidgetRef ref,
  PageTool tool, {
  required ScanDocument document,
  required ScanPage page,
  required int pageCount,
}) async {
  final l10n = AppLocalizations.of(context);
  final id = document.id;
  final undo = ref.read(documentUndoProvider(id).notifier);
  switch (tool) {
    case PageTool.edit:
      await openReview(context, documentId: id, pageId: page.id);
    case PageTool.look:
      final before = page.look;
      final look = await openLooks(context, ref, documentId: id, page: page);
      if (look == null) return;
      undo.offer(
        l10n.documentLookChanged,
        () => ref
            .read(documentControllerProvider(id).notifier)
            .setLook(page.id, before),
      );
    case PageTool.corners:
      await chooseCrop(context, ref, documentId: id, page: page);
    case PageTool.brightness:
      await AdjustSheet.show(context, documentId: id, pageId: page.id);
    case PageTool.trim:
      await context.push(AppRoutes.trimPath(id, page.id));
    case PageTool.rotateLeft || PageTool.rotateRight:
      final turns = tool == PageTool.rotateRight ? 1 : 3;
      await rotatePage(
        ref,
        documentId: id,
        pageId: page.id,
        quarterTurns: turns,
      );
      undo.offer(
        l10n.documentPageRotated,
        () => rotatePage(
          ref,
          documentId: id,
          pageId: page.id,
          quarterTurns: 4 - turns,
        ),
      );
    case PageTool.allTools:
      await openPageTools(
        context,
        ref,
        documentId: id,
        page: page,
        pageCount: pageCount,
      );
    case PageTool.share:
      await ExportSheet.show(context, document, pageIds: [page.id]);
    case PageTool.text:
      await context.push(AppRoutes.documentTextLocation(id, pageId: page.id));
    case PageTool.sign:
      await context.push('${AppRoutes.signPath(id)}?page=${page.id}');
    case PageTool.codes:
      await showPageCodes(context, page.id);
    case PageTool.copyImage:
      return;
  }
}
