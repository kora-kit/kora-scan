import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension PdfImportText on AppLocalizations {
  String pdfImportFailure(PdfImportFailure failure) => switch (failure) {
    PdfNotSupported() => pdfImportNotSupported,
    PdfDamaged() => pdfImportDamaged,
    PdfProtected() => pdfImportProtected,
    PdfTooLarge() => pdfImportTooLarge,
    PdfTooManyPages() => pdfImportTooManyPages,
    PdfFolderMissing() => pdfImportFolderMissing,
    PdfUnexpected(:final code) => pdfImportUnexpected(code),
  };

  String pdfImportAdvice(PdfImportFailure failure) => switch (failure) {
    PdfNotSupported() => exportImportAdviceNotSupported,
    PdfDamaged() => exportImportAdviceDamaged,
    PdfProtected() => exportImportAdviceProtected,
    PdfTooLarge() || PdfTooManyPages() => exportImportAdviceTooBig,
    PdfFolderMissing() => exportImportAdviceFolder,
    PdfUnexpected() => exportImportAdviceUnexpected,
  };
}
