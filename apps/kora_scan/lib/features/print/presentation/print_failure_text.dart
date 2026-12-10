import 'package:kora_scan/features/print/domain/print_failure.dart';
import 'package:kora_scan/l10n/app_localizations.dart';

extension PrintFailureText on AppLocalizations {
  String printFailure(PrintFailure failure) => switch (failure) {
    PrintCancelled() => exportFailureCancelled,
    PrintDocumentMissing() => exportFailureMissing,
    PrintPageUnreadable() => printPageUnreadable,
    PrintNotPrepared() => printNotPrepared,
    PrintUnavailable() => printUnavailable,
    PrintUnexpected(:final code) => exportFailureUnexpected(code),
  };
}
