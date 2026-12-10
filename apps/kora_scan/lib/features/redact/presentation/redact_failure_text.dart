import 'package:kora_scan/features/redact/domain/redact_failure.dart';
import 'package:kora_scan/l10n/app_localizations.dart';

extension RedactFailureText on AppLocalizations {
  String redactFailure(RedactFailure failure) => switch (failure) {
    RedactCancelled() => signCancelled,
    RedactNothingBoxed() => redactNothingBoxed,
    RedactBoxOutOfPage() => redactBoxOutOfPage,
    RedactBoxTooSmall() => redactBoxTooSmall,
    RedactDocumentMissing() => signDocumentMissing,
    RedactPageUnreadable() => signPageUnreadable,
    RedactUnexpected(:final code) => signUnexpected(code),
  };
}
