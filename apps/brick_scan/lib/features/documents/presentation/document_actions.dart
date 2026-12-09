import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_title_sheet.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _DocumentAction { exportPdf, rename, delete }

Future<void> showDocumentActions(
  BuildContext context,
  WidgetRef ref,
  ScanDocument document,
) async {
  final l10n = AppLocalizations.of(context);
  final action = await BrickActionSheet.show<_DocumentAction>(
    context: context,
    title: document.title,
    actions: [
      BrickSheetAction(
        value: _DocumentAction.exportPdf,
        label: l10n.exportPdfMenu,
        icon: Icons.picture_as_pdf_outlined,
      ),
      BrickSheetAction(
        value: _DocumentAction.rename,
        label: l10n.vaultRename,
        icon: Icons.drive_file_rename_outline,
      ),
      BrickSheetAction(
        value: _DocumentAction.delete,
        label: l10n.documentDelete,
        icon: Icons.delete_outline,
        destructive: true,
      ),
    ],
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _DocumentAction.exportPdf:
      await ExportSheet.show(context, document);
    case _DocumentAction.rename:
      await DocumentTitleSheet.show(context, document);
    case _DocumentAction.delete:
      await _confirmDelete(context, ref, document);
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
    message: l10n.documentDeleteMessage(document.title),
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
