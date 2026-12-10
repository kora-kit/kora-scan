import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/combine/presentation/merge_sheet.dart';
import 'package:brick_scan/features/combine/presentation/split_sheet.dart';
import 'package:brick_scan/features/document_view/domain/document_tool.dart';
import 'package:brick_scan/features/document_view/presentation/copy_text.dart';
import 'package:brick_scan/features/document_view/presentation/document_info_sheet.dart';
import 'package:brick_scan/features/document_view/presentation/document_pin.dart';
import 'package:brick_scan/features/document_view/presentation/document_undo.dart';
import 'package:brick_scan/features/document_view/presentation/page_tool_links.dart';
import 'package:brick_scan/features/document_view/presentation/recognition_sheet.dart';
import 'package:brick_scan/features/document_view/presentation/view_settings.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_title_sheet.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/library/presentation/library_banners.dart';
import 'package:brick_scan/features/library/presentation/move_documents_sheet.dart';
import 'package:brick_scan/features/print/presentation/print_sheet.dart';
import 'package:brick_scan/features/text/presentation/contact_sheet.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const Set<DocumentTool> pendingTools = {};

Future<void> runDocumentTool(
  BuildContext context,
  WidgetRef ref,
  DocumentTool tool,
  ScanDocument document,
) async {
  final id = document.id;
  switch (tool) {
    case DocumentTool.share || DocumentTool.watermark:
      await ExportSheet.show(context, document);
    case DocumentTool.sign:
      await context.push(AppRoutes.signPath(id));
    case DocumentTool.stamps:
      await context.push('${AppRoutes.signPath(id)}?stamp=text');
    case DocumentTool.redact:
      await context.push(AppRoutes.redactPath(id));
    case DocumentTool.print:
      await PrintSheet.show(context, document);
    case DocumentTool.merge:
      await MergeSheet.show(context, document);
    case DocumentTool.split:
      await SplitSheet.show(context, document);
    case DocumentTool.text:
      await context.push(AppRoutes.documentTextLocation(id));
    case DocumentTool.find:
      await context.push(AppRoutes.pageViewLocation(id, find: ''));
    case DocumentTool.copyText:
      await copyDocumentText(context, ref, id);
    case DocumentTool.editPages:
      await openReview(context, documentId: id);
    case DocumentTool.rename:
      await DocumentTitleSheet.show(context, document);
    case DocumentTool.pin || DocumentTool.unpin:
      await _pin(context, ref, document, pinned: tool == DocumentTool.pin);
    case DocumentTool.move:
      await showMoveDocuments(context, [document]);
    case DocumentTool.delete:
      await _confirmDelete(context, ref, document);
    case DocumentTool.info:
      await DocumentInfoSheet.show(context, document);
    case DocumentTool.recognition:
      await RecognitionSheet.show(context, document);
    case DocumentTool.contact:
      await ContactSheet.show(context, document);
    case DocumentTool.largerPages:
      await ref.read(pageColumnsProvider.notifier).change(-1);
    case DocumentTool.smallerPages:
      await ref.read(pageColumnsProvider.notifier).change(1);
    case DocumentTool.pageGrid:
      await context.push(AppRoutes.pagesPath(id));
    case DocumentTool.addPages:
      final l10n = AppLocalizations.of(context);
      final fromCamera = await BrickActionSheet.show<bool>(
        context: context,
        title: l10n.documentToolAddPages,
        actions: [
          BrickSheetAction(
            value: true,
            label: l10n.addPagesCamera,
            icon: Icons.photo_camera_outlined,
          ),
          BrickSheetAction(
            value: false,
            label: l10n.addPagesPictures,
            icon: Icons.add_photo_alternate_outlined,
          ),
        ],
      );
      if (fromCamera == null || !context.mounted) return;
      if (fromCamera) {
        await context.push(
          AppRoutes.captureLocation(document.folderId, documentId: id),
        );
        ref.invalidate(documentControllerProvider(id));
      } else {
        await ref.read(documentControllerProvider(id).notifier).addPictures();
      }
  }
}

Future<void> _pin(
  BuildContext context,
  WidgetRef ref,
  ScanDocument document, {
  required bool pinned,
}) async {
  final l10n = AppLocalizations.of(context);
  final pins = ref.read(documentPinsProvider.notifier);
  final result = await pins.pin(document.id, pinned: pinned);
  if (!context.mounted) return;
  switch (result) {
    case Err(:final failure):
      BrickToast.show(context, message: l10n.libraryFailure(failure));
    case Ok(:final value):
      ref
          .read(documentUndoProvider(document.id).notifier)
          .offer(
            pinned
                ? l10n.libraryPinnedNotice(1)
                : l10n.libraryUnpinnedNotice(1),
            () => pins.restore(document.id, value),
          );
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  ScanDocument document,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await BrickConfirmSheet.show(
    context: context,
    title: l10n.documentDeleteTitle,
    message: l10n.documentDeleteMessage(document.title, keepDeletedDays),
    confirmLabel: l10n.documentDelete,
    cancelLabel: l10n.documentKeep,
  );
  if (!confirmed || !context.mounted) return;
  final controller = ref.read(documentControllerProvider(document.id).notifier);
  final failure = await controller.delete();
  if (!context.mounted) return;
  if (failure == null) {
    context.pop();
    return;
  }
  ref.read(documentNoticeProvider(document.id).notifier).failure = failure;
}
