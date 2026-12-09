import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/domain/hint_tracker.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension CaptureText on AppLocalizations {
  String captureFailure(CaptureFailure failure) => switch (failure) {
    CaptureUnreadable() => captureFailureUnreadable,
    CaptureTooLarge() => captureFailureTooLarge,
    CaptureCameraStopped() => captureFailureCameraStopped,
    CaptureNotFound() => captureFailureNotFound,
    CaptureUnexpected(:final code) => captureFailureUnexpected(code),
  };

  String captureHint(CaptureHint hint) => switch (hint) {
    CaptureHint.pointAtPage => captureHintPointAtPage,
    CaptureHint.moveCloser => captureHintMoveCloser,
    CaptureHint.dark => captureHintDark,
    CaptureHint.glare => captureHintGlare,
    CaptureHint.takeByHand => captureHintTakeByHand,
  };

  String captureGuide(CaptureGuide guide) => switch (guide) {
    CaptureGuide.document => captureGuideDocument,
    CaptureGuide.idCard => captureGuideIdCard,
    CaptureGuide.book => captureGuideBook,
    CaptureGuide.businessCard => captureGuideBusinessCard,
  };

  String captureLight(LightMode light) => switch (light) {
    LightMode.auto => captureLightAuto,
    LightMode.on => captureLightOn,
    LightMode.off => captureLightOff,
  };
}
