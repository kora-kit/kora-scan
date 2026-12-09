import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension CaptureFailureText on AppLocalizations {
  String captureFailure(CaptureFailure failure) => switch (failure) {
    CaptureUnreadable() => captureFailureUnreadable,
    CaptureTooLarge() => captureFailureTooLarge,
    CaptureCameraStopped() => captureFailureCameraStopped,
    CaptureNotFound() => captureFailureNotFound,
    CaptureUnexpected(:final code) => captureFailureUnexpected(code),
  };
}
