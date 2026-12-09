import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension TextFailureText on AppLocalizations {
  String textFailure(TextFailure failure) => switch (failure) {
    TextCancelled() => textFailureCancelled,
    TextBusy() => textFailureBusy,
    TextDocumentMissing() => textFailureMissing,
    TextUnsupportedLanguage() => textFailureLanguage,
    TextNotRead() => textFailureNotRead,
    TextMoreThanOnePage() => textFailureManyPages,
    TextContactEmpty() => textFailureContactEmpty,
    TextNotWritten() => textFailureNotWritten,
    TextUnexpected(:final code) => textFailureUnexpected(code),
  };
}
