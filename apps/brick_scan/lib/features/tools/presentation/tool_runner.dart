import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_settings_controller.dart';
import 'package:brick_scan/features/capture/presentation/session_look.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/library/presentation/library_import.dart';
import 'package:brick_scan/features/long_picture/presentation/long_picture_sheet.dart';
import 'package:brick_scan/features/photo_save/presentation/pages_to_photos_sheet.dart';
import 'package:brick_scan/features/print/presentation/print_sheet.dart';
import 'package:brick_scan/features/tools/domain/scan_tool.dart';
import 'package:brick_scan/features/tools/presentation/document_picker_sheet.dart';
import 'package:brick_scan/features/tools/presentation/page_picker_sheet.dart';
import 'package:brick_scan/features/tools/presentation/recent_tools.dart';
import 'package:brick_scan/features/tools/presentation/tool_start_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Future<void> runScanTool(
  BuildContext context,
  WidgetRef ref,
  ScanTool tool,
) async {
  ref.read(recentToolsProvider.notifier).opened(tool);
  if (tool.needsFile) {
    final chosen = await ToolStartSheet.show(context, tool);
    if (chosen == null || !context.mounted) return;
    await importLibraryTextFiles(context, ref, null);
    return;
  }
  if (!tool.needsDocument) {
    await _open(context, ref, tool);
    return;
  }
  final source = await ToolStartSheet.show(context, tool);
  if (source == null || !context.mounted) return;
  ScanDocument? brought;
  switch (source) {
    case ToolSource.documents:
      break;
    case ToolSource.photos:
      brought = await pickLibraryPictures(context, ref, null);
    case ToolSource.files:
      brought = await pickLibraryPdf(context, ref, null);
  }
  if (!context.mounted) return;
  if (brought != null) {
    await _openWith(context, ref, tool, brought);
    return;
  }
  if (source != ToolSource.documents) return;
  final pick = await DocumentPickerSheet.show(context, tool);
  if (!context.mounted) return;
  switch (pick) {
    case null:
      return;
    case PickedScan():
      await _open(context, ref, ScanTool.scanPages);
    case PickedImport():
      await showLibraryImport(context, ref, null);
    case PickedDocument(:final document):
      await _openWith(context, ref, tool, document);
  }
}

Future<void> _scan(
  BuildContext context,
  WidgetRef ref,
  CaptureGuide guide, {
  PageLook? look,
}) async {
  final session = ref.read(sessionLookProvider.notifier);
  await ref.read(captureSettingsControllerProvider.notifier).setGuide(guide);
  if (!context.mounted) return;
  if (look != null) session.look = look;
  try {
    await context.push(AppRoutes.captureLocation(null));
  } finally {
    if (look != null) session.look = null;
  }
}

Future<void> _open(BuildContext context, WidgetRef ref, ScanTool tool) async {
  switch (tool) {
    case ScanTool.scanPages:
      await _scan(context, ref, CaptureGuide.document);
    case ScanTool.idCard:
      await _scan(context, ref, CaptureGuide.idCard);
    case ScanTool.book:
      await _scan(context, ref, CaptureGuide.book);
    case ScanTool.businessCard:
      await _scan(context, ref, CaptureGuide.businessCard);
    case ScanTool.whiteboard:
      await _scan(
        context,
        ref,
        CaptureGuide.document,
        look: PageLook.whiteboard,
      );
    case ScanTool.importPictures:
      await importLibraryPictures(context, ref, null);
    case ScanTool.importPdfs:
      await importLibraryPdfs(context, ref, null);
    case ScanTool.lockApp:
      await context.push(AppRoutes.settings);
    case ScanTool.textFile ||
        ScanTool.longPicture ||
        ScanTool.pagesToPhotos ||
        ScanTool.textToPdf ||
        ScanTool.markdownToPdf ||
        ScanTool.sign ||
        ScanTool.erase ||
        ScanTool.blackOut ||
        ScanTool.stamps ||
        ScanTool.watermark ||
        ScanTool.password ||
        ScanTool.makeSmaller ||
        ScanTool.merge ||
        ScanTool.takeOutPages ||
        ScanTool.reorderPages ||
        ScanTool.print:
      return;
  }
}

Future<void> _openWith(
  BuildContext context,
  WidgetRef ref,
  ScanTool tool,
  ScanDocument document,
) async {
  final id = document.id;
  switch (tool) {
    case ScanTool.textFile:
      await ExportSheet.show(context, document, format: ExportFormat.text);
    case ScanTool.longPicture:
      await LongPictureSheet.show(context, document);
    case ScanTool.pagesToPhotos:
      await PagesToPhotosSheet.show(context, document);
    case ScanTool.watermark || ScanTool.password || ScanTool.makeSmaller:
      await ExportSheet.show(context, document, format: ExportFormat.pdf);
    case ScanTool.sign:
      await context.push(AppRoutes.signPath(id));
    case ScanTool.stamps:
      await context.push(AppRoutes.stampsLocation(id));
    case ScanTool.blackOut:
      await context.push(AppRoutes.redactPath(id));
    case ScanTool.merge:
      await context.push(AppRoutes.mergeLocation([id]));
    case ScanTool.takeOutPages:
      await context.push(AppRoutes.splitLocation(id));
    case ScanTool.reorderPages:
      await context.push(AppRoutes.pagesPath(id));
    case ScanTool.print:
      await PrintSheet.show(context, document);
    case ScanTool.erase:
      await _erase(context, ref, document);
    case ScanTool.scanPages ||
        ScanTool.idCard ||
        ScanTool.book ||
        ScanTool.businessCard ||
        ScanTool.whiteboard ||
        ScanTool.importPictures ||
        ScanTool.importPdfs ||
        ScanTool.textToPdf ||
        ScanTool.markdownToPdf ||
        ScanTool.lockApp:
      return;
  }
}

Future<void> _erase(
  BuildContext context,
  WidgetRef ref,
  ScanDocument document,
) async {
  final detail = await ref
      .read(documentRepositoryProvider)
      .getDocument(document.id);
  if (!context.mounted) return;
  switch (detail) {
    case Err(:final failure):
      BrickToast.show(
        context,
        message: AppLocalizations.of(context).documentFailure(failure),
        tone: BrickTone.danger,
        icon: Icons.error_outline,
        live: true,
      );
    case Ok(:final value):
      final pages = value.pages;
      final pageId = pages.length == 1
          ? pages.single.id
          : await PagePickerSheet.show(context, pages);
      if (pageId == null || !context.mounted) return;
      await context.push(AppRoutes.erasePath(document.id, pageId));
  }
}
