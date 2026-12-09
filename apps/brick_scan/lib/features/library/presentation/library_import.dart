import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_controller.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_summary_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _ImportChoice { images, pdfs, find }

Future<void> showLibraryImport(
  BuildContext context,
  WidgetRef ref,
  String? folderId,
) async {
  final l10n = AppLocalizations.of(context);
  final choice = await BrickActionSheet.show<_ImportChoice>(
    context: context,
    title: l10n.documentsImportTitle,
    cancelLabel: l10n.libraryCancel,
    actions: [
      BrickSheetAction(
        value: _ImportChoice.images,
        label: l10n.documentsImportImages,
        icon: Icons.add_photo_alternate_outlined,
      ),
      BrickSheetAction(
        value: _ImportChoice.pdfs,
        label: l10n.documentsImportPdfs,
        icon: Icons.picture_as_pdf_outlined,
      ),
      BrickSheetAction(
        value: _ImportChoice.find,
        label: l10n.finderMenu,
        icon: Icons.image_search_outlined,
      ),
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _ImportChoice.images:
      await importLibraryPictures(context, ref, folderId);
    case _ImportChoice.pdfs:
      await importLibraryPdfs(context, ref, folderId);
    case _ImportChoice.find:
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
