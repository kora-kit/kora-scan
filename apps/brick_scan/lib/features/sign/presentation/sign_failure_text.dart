import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension SignFailureText on AppLocalizations {
  String signFailure(SignFailure failure) => switch (failure) {
    SignCancelled() => signCancelled,
    SignEmptyDrawing() => signEmptyDrawing,
    SignSignatureMissing() => signSignatureMissing,
    SignOutOfBounds() => signOutOfBounds,
    SignTextTooLong() => signTextTooLong,
    SignTextUnsupported() => signTextUnsupported,
    SignDocumentMissing() => signDocumentMissing,
    SignPageUnreadable() => signPageUnreadable,
    SignNoInk() => signNoInk,
    SignPhotoUnreadable() => signPhotoUnreadable,
    SignPhotoTooLarge() => signPhotoTooLarge,
    SignUnexpected(:final code) => signUnexpected(code),
  };
}
