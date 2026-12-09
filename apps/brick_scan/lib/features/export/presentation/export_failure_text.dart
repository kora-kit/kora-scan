import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension ExportFailureText on AppLocalizations {
  String exportFailure(ExportFailure failure) => switch (failure) {
    ExportCancelled() => exportFailureCancelled,
    ExportBusy() => exportFailureBusy,
    ExportDocumentMissing() => exportFailureMissing,
    ExportPageUnreadable() => exportFailureUnreadable,
    ExportNotWritten() => exportFailureNotWritten,
    ExportTargetTooSmall() => exportFailureTargetTooSmall,
    ExportBadPassword() => exportFailureBadPassword,
    ExportWatermarkText() => exportFailureWatermarkText,
    ExportUnexpected(:final code) => exportFailureUnexpected(code),
  };
}
