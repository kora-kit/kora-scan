import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/documents/presentation/import_choice.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_controller.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_summary_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showLibraryImport(
  BuildContext context,
  WidgetRef ref,
  String? folderId,
) async {
  final choice = await showImportChoices(
    context,
    cancelLabel: AppLocalizations.of(context).libraryCancel,
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case ImportChoice.images:
      await importLibraryPictures(context, ref, folderId);
    case ImportChoice.pdfs:
      await importLibraryPdfs(context, ref, folderId);
    case ImportChoice.textFiles:
      await importLibraryTextFiles(context, ref, folderId);
    case ImportChoice.find:
      await context.push(AppRoutes.finderLocation(folderId));
  }
}

Future<void> importLibraryPictures(
  BuildContext context,
  WidgetRef ref,
  String? folderId,
) async {
  final l10n = AppLocalizations.of(context);
  final failure = await ref
      .read(folderDocumentsControllerProvider(folderId).notifier)
      .importImages(l10n.defaultTitle);
  if (failure != null && context.mounted) {
    BrickToast.show(
      context,
      message: l10n.documentFailure(failure),
      tone: BrickTone.danger,
      icon: Icons.error_outline,
      live: true,
    );
  }
}

Future<void> importLibraryPdfs(
  BuildContext context,
  WidgetRef ref,
  String? folderId,
) async {
  final l10n = AppLocalizations.of(context);
  final summary = await ref
      .read(pdfImportControllerProvider(folderId).notifier)
      .importPdfs(l10n.pdfImportUntitled);
  if (summary != null && context.mounted) {
    await PdfImportSummarySheet.show(context, summary);
  }
}

Future<void> importLibraryTextFiles(
  BuildContext context,
  WidgetRef ref,
  String? folderId,
) async {
  final l10n = AppLocalizations.of(context);
  final summary = await ref
      .read(pdfImportControllerProvider(folderId).notifier)
      .importTextFiles(l10n.textImportUntitled);
  if (summary != null && context.mounted) {
    await PdfImportSummarySheet.show(context, summary);
  }
}
