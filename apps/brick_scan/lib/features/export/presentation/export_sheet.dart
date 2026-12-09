import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/presentation/export_controller.dart';
import 'package:brick_scan/features/export/presentation/export_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ExportSheet extends ConsumerStatefulWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) =>
      BrickBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).exportPdfTitle,
        builder: (_) => ExportSheet(document: document),
      );

  @override
  ConsumerState<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<ExportSheet> {
  ExportPaper? _paper;

  ExportPaper get _chosen =>
      _paper ??
      ExportPaper.defaultFor(Localizations.localeOf(context).countryCode);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = exportControllerProvider(widget.document.id);
    ref.listen(provider, (previous, next) {
      if (next.phase == ExportPhase.done) Navigator.of(context).pop();
    });
    final export = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final failure = export.failure;
    final spacing = context.brick.spacing;
    final working =
        export.phase == ExportPhase.running ||
        export.phase == ExportPhase.sharing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          BrickStatusBanner(
            message: l10n.exportFailure(failure),
            tone: BrickTone.danger,
            icon: Icons.error_outline,
          ),
          SizedBox(height: spacing.md),
        ],
        if (working)
          BrickProgress(
            label: l10n.exportPreparing,
            value: export.total == 0 ? null : export.done / export.total,
            detail: export.total == 0
                ? null
                : l10n.exportPagesDone(export.done, export.total),
            cancelLabel: export.phase == ExportPhase.running
                ? l10n.exportCancel
                : null,
            onCancel: controller.cancel,
            cancelling: export.cancelling,
          )
        else ...[
          BrickSegmentedChoice<ExportPaper>(
            segments: [
              BrickSegment(value: ExportPaper.a4, label: l10n.exportPaperA4),
              BrickSegment(
                value: ExportPaper.letter,
                label: l10n.exportPaperLetter,
              ),
              BrickSegment(
                value: ExportPaper.fitImage,
                label: l10n.exportPaperFit,
              ),
            ],
            selected: _chosen,
            onChanged: (paper) => setState(() => _paper = paper),
          ),
          SizedBox(height: spacing.lg),
          BrickButton(
            label: l10n.exportPdfAction,
            icon: Icons.ios_share,
            expand: true,
            onPressed: () => controller.exportPdf(
              title: widget.document.title,
              paper: _chosen,
            ),
          ),
        ],
      ],
    );
  }
}
