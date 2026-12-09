import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension DocumentFailureText on AppLocalizations {
  String documentFailure(DocumentFailure failure) => switch (failure) {
    DocumentNotFound() => documentFailureNotFound,
    DocumentFolderNotFound() => documentFailureFolderNotFound,
    DocumentPageNotFound() => documentFailurePageNotFound,
    DocumentInvalidTitle() => documentFailureInvalidTitle,
    DocumentImageUnreadable() => documentFailureImageUnreadable,
    DocumentImageTooLarge() => documentFailureImageTooLarge,
    DocumentTooManyPages() => documentFailureTooManyPages,
    DocumentLastPage() => documentFailureLastPage,
    DocumentInvalidCorners() => documentFailureInvalidCorners,
    DocumentPdfPageFixed() => documentFailurePdfPageFixed,
    DocumentTrimTooSmall() => documentFailureTrimTooSmall,
    DocumentInvalidTrim() => documentFailureInvalidTrim,
    DocumentUnexpected(:final code) => documentFailureUnexpected(code),
  };
}
