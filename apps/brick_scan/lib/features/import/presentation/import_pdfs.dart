import 'package:brick_scan/features/pdf_import/presentation/pdf_import_controller.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_summary_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> importPdfs(
  BuildContext context,
  WidgetRef ref,
  String? folderId,
) async {
  final summary = await ref
      .read(pdfImportControllerProvider(folderId).notifier)
      .importPdfs(AppLocalizations.of(context).pdfImportUntitled);
  if (summary != null && context.mounted) {
    await PdfImportSummarySheet.show(context, summary);
  }
}
