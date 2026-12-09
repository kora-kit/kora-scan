import 'package:brick_scan/features/pdf_import/presentation/pdf_import_controller.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class PdfImportSummarySheet extends StatelessWidget {
  const new({required this.summary, super.key});

  final PdfImportSummary summary;

  static Future<void> show(BuildContext context, PdfImportSummary summary) =>
      BrickBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).pdfImportSummaryTitle,
        builder: (_) => PdfImportSummarySheet(summary: summary),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(
          message: l10n.pdfImportSummary(
            summary.imported.length,
            summary.refused.length,
          ),
          tone: summary.refused.isEmpty ? BrickTone.success : BrickTone.warning,
          icon: summary.refused.isEmpty
              ? Icons.check_circle_outline
              : Icons.warning_amber_outlined,
        ),
        for (final title in summary.imported)
          BrickListItem(icon: Icons.picture_as_pdf_outlined, title: title),
        for (final refused in summary.refused)
          BrickListItem(
            icon: Icons.block,
            title: refused.name,
            subtitle: l10n.pdfImportFailure(refused.failure),
          ),
      ],
    );
  }
}
