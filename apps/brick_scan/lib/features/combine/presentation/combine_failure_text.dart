import 'package:brick_scan/features/combine/domain/combine_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension CombineFailureText on AppLocalizations {
  String combineFailure(CombineFailure failure) => switch (failure) {
    CombineNeedsUnlock() => combineNeedsUnlock,
    CombineCancelled() => combineCancelled,
    CombineDocumentMissing() => combineDocumentMissing,
    CombinePageUnreadable() => combinePageUnreadable,
    CombineTooManyPages() => combineTooManyPages,
    CombineInvalidRange() => combineInvalidRange,
    CombineInvalidTitle() => combineInvalidTitle,
    CombineUnexpected(:final code) => combineUnexpected(code),
  };
}
