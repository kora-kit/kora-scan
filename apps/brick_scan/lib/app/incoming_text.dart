import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/incoming/domain/incoming_failure.dart';
import 'package:brick_scan/features/incoming/domain/incoming_files.dart';
import 'package:brick_scan/features/pdf_import/presentation/pdf_import_text.dart';
import 'package:brick_scan/features/vault/presentation/vault_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension IncomingText on AppLocalizations {
  String incomingFailure(IncomingFailure failure) => switch (failure) {
    IncomingNotAccepted(:final refusal) => switch (refusal) {
      IncomingRefusal.unsupported => incomingUnsupported,
      IncomingRefusal.tooLarge => incomingTooLarge,
      IncomingRefusal.tooMany => incomingTooMany(maxIncomingPictures),
      IncomingRefusal.unreadable => incomingUnreadable,
    },
    IncomingPicturesFailed(:final failure) => documentFailure(failure),
    IncomingPdfFailed(:final failure) => pdfImportFailure(failure),
    IncomingVaultFailed(:final failure) => vaultFailure(failure),
  };
}
