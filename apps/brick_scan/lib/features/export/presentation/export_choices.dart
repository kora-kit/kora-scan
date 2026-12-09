import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

enum ExportKind { pdf, images }

class ExportChoices extends StatelessWidget {
  const new({
    required this.kind,
    required this.paper,
    required this.format,
    required this.onKind,
    required this.onPaper,
    required this.onFormat,
    super.key,
  });

  final ExportKind kind;
  final ExportPaper paper;
  final ImageFileFormat format;
  final ValueChanged<ExportKind> onKind;
  final ValueChanged<ExportPaper> onPaper;
  final ValueChanged<ImageFileFormat> onFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickSegmentedChoice<ExportKind>(
          segments: [
            BrickSegment(
              value: ExportKind.pdf,
              label: l10n.exportKindPdf,
              icon: Icons.picture_as_pdf_outlined,
            ),
            BrickSegment(
              value: ExportKind.images,
              label: l10n.exportKindImages,
              icon: Icons.image_outlined,
            ),
          ],
          selected: kind,
          onChanged: onKind,
        ),
        SizedBox(height: context.brick.spacing.md),
        switch (kind) {
          ExportKind.pdf => BrickSegmentedChoice<ExportPaper>(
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
            selected: paper,
            onChanged: onPaper,
          ),
          ExportKind.images => BrickSegmentedChoice<ImageFileFormat>(
            segments: [
              BrickSegment(
                value: ImageFileFormat.jpeg,
                label: l10n.exportFormatJpeg,
              ),
              BrickSegment(
                value: ImageFileFormat.png,
                label: l10n.exportFormatPng,
              ),
            ],
            selected: format,
            onChanged: onFormat,
          ),
        },
      ],
    );
  }
}
