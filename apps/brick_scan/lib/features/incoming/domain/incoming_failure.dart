import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/incoming/domain/incoming_files.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';

sealed class IncomingFailure {
  const new();
}

final class IncomingNotAccepted extends IncomingFailure {
  const new(this.refusal);

  final IncomingRefusal refusal;
}

final class IncomingPicturesFailed extends IncomingFailure {
  const new(this.failure);

  final DocumentFailure failure;
}

final class IncomingPdfFailed extends IncomingFailure {
  const new(this.failure);

  final PdfImportFailure failure;
}

final class IncomingVaultFailed extends IncomingFailure {
  const new(this.failure);

  final VaultFailure failure;
}
