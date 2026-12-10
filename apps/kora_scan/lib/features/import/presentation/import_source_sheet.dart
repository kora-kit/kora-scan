import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

enum ImportSource { photos, files }

Future<ImportSource?> showImportSourceSheet(
  BuildContext context, {
  bool intoScan = false,
}) {
  final l10n = AppLocalizations.of(context);
  return KoraActionSheet.show<ImportSource>(
    context: context,
    title: l10n.captureImportTitle,
    message: intoScan ? l10n.captureImportIntoScan : null,
    cancelLabel: l10n.captureImportCancel,
    actions: [
      KoraSheetAction(
        value: ImportSource.photos,
        label: l10n.captureImportPhotos,
        icon: Icons.photo_library_outlined,
      ),
      KoraSheetAction(
        value: ImportSource.files,
        label: l10n.captureImportFiles,
        icon: Icons.picture_as_pdf_outlined,
      ),
    ],
  );
}
