import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_repository.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

class BridgePdfImportRepository implements PdfImportRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<Result<ScanDocument, PdfImportFailure>> importPdf({
    required String path,
    required String? folderId,
    required String title,
  }) async {
    try {
      final document = await (await _engine()).importPdf(
        path: path,
        folderId: folderId,
        title: title,
      );
      return Ok(BridgeDocumentRepository.documentFromRust(document));
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.pdf.unsupported' => const PdfNotSupported(),
        'scan.pdf.damaged' || 'scan.image.not_found' => const PdfDamaged(),
        'scan.pdf.protected' => const PdfProtected(),
        'scan.pdf.too_large' => const PdfTooLarge(),
        'scan.pdf.too_many_pages' => const PdfTooManyPages(),
        'scan.folder.not_found' => const PdfFolderMissing(),
        final code => PdfUnexpected(code),
      });
    }
  }
}
