import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

enum ImportSource { photos, files }

Future<ImportSource?> showImportSourceSheet(
  BuildContext context, {
  bool intoScan = false,
}) {
  final l10n = AppLocalizations.of(context);
  return BrickActionSheet.show<ImportSource>(
    context: context,
    title: l10n.captureImportTitle,
    message: intoScan ? l10n.captureImportIntoScan : null,
    cancelLabel: l10n.captureImportCancel,
    actions: [
      BrickSheetAction(
        value: ImportSource.photos,
        label: l10n.captureImportPhotos,
        icon: Icons.photo_library_outlined,
      ),
      BrickSheetAction(
        value: ImportSource.files,
        label: l10n.captureImportFiles,
        icon: Icons.picture_as_pdf_outlined,
      ),
    ],
  );
}
