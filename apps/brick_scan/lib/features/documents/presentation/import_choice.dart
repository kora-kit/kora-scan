import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

enum ImportChoice { images, pdfs, textFiles, find }

Future<ImportChoice?> showImportChoices(
  BuildContext context, {
  String? cancelLabel,
}) {
  final l10n = AppLocalizations.of(context);
  return BrickActionSheet.show<ImportChoice>(
    context: context,
    title: l10n.documentsImportTitle,
    cancelLabel: cancelLabel,
    actions: [
      BrickSheetAction(
        value: ImportChoice.images,
        label: l10n.documentsImportImages,
        icon: Icons.add_photo_alternate_outlined,
      ),
      BrickSheetAction(
        value: ImportChoice.pdfs,
        label: l10n.documentsImportPdfs,
        icon: Icons.picture_as_pdf_outlined,
      ),
      BrickSheetAction(
        value: ImportChoice.textFiles,
        label: l10n.documentsImportTextFiles,
        icon: Icons.notes_rounded,
      ),
      BrickSheetAction(
        value: ImportChoice.find,
        label: l10n.finderMenu,
        icon: Icons.image_search_outlined,
      ),
    ],
  );
}
