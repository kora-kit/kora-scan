import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_controller.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class PdfImportSummarySheet extends StatelessWidget {
  const new({required this.summary, super.key});

  final PdfImportSummary summary;

  static Future<void> show(
    BuildContext context,
    PdfImportSummary summary,
  ) async {
    final router = GoRouter.of(context);
    final opened = await BrickBottomSheet.show<ScanDocument>(
      context: context,
      title: AppLocalizations.of(context).pdfImportSummaryTitle,
      builder: (_) => PdfImportSummarySheet(summary: summary),
    );
    if (opened != null) {
      await router.push<void>(AppRoutes.documentPath(opened.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: BrickStatusBanner(
            message: l10n.pdfImportSummary(
              summary.imported.length,
              summary.refused.length,
            ),
            tone: summary.refused.isEmpty
                ? BrickTone.success
                : BrickTone.warning,
            icon: summary.refused.isEmpty
                ? Icons.check_circle_outline_rounded
                : Icons.warning_amber_rounded,
          ),
        ),
        for (final refused in summary.refused) ...[
          SizedBox(height: spacing.sm),
          _RefusedRow(name: refused.name, failure: refused.failure),
        ],
        if (summary.imported.isNotEmpty) ...[
          SizedBox(height: spacing.md),
          BrickListSection(
            header: l10n.exportImportedHeader,
            children: [
              for (final document in summary.imported)
                BrickListItem(
                  icon: Icons.picture_as_pdf_outlined,
                  title: document.title,
                  value: l10n.documentsPageCount(document.pageCount),
                  onTap: () => Navigator.of(context).pop(document),
                ),
            ],
          ),
        ],
        SizedBox(height: spacing.lg),
        BrickButton(
          label: l10n.exportDone,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _RefusedRow extends StatelessWidget {
  const new({required this.name, required this.failure});

  final String name;
  final PdfImportFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickExpandable(
      icon: Icons.block_rounded,
      hue: BrickHue.rose,
      title: name,
      subtitle: l10n.pdfImportFailure(failure),
      child: Text(
        l10n.pdfImportAdvice(failure),
        style: context.brick.typography.body,
      ),
    );
  }
}
