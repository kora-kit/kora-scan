import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_repository.dart';
import 'package:brick_scan/features/pdf_import/domain/text_file.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

class BridgePdfImportRepository implements PdfImportRepository {
  const new(this._engine, {this._paper = _a4});

  final Future<rust.ScanEngine> Function() _engine;
  final ExportPaper Function() _paper;

  static ExportPaper _a4() => ExportPaper.a4;

  @override
  Future<Result<ScanDocument, PdfImportFailure>> importPdf({
    required String path,
    required String? folderId,
    required String title,
  }) async {
    try {
      final engine = await _engine();
      final document = switch (textFileKind(path)) {
        null => await engine.importPdf(
          path: path,
          folderId: folderId,
          title: title,
        ),
        final kind => await engine.importText(
          path: path,
          folderId: folderId,
          title: title,
          paper: _paper().code,
          markdown: kind == TextFileKind.markdown,
        ),
      };
      return Ok(BridgeDocumentRepository.documentFromRust(document));
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.pdf.unsupported' => const PdfNotSupported(),
        'scan.pdf.damaged' || 'scan.image.not_found' => const PdfDamaged(),
        'scan.pdf.protected' => const PdfProtected(),
        'scan.pdf.too_large' => const PdfTooLarge(),
        'scan.pdf.too_many_pages' => const PdfTooManyPages(),
        'scan.folder.not_found' => const PdfFolderMissing(),
        'scan.text_file.too_large' => const TextFileTooLarge(),
        'scan.text_file.not_text' => const TextFileNotText(),
        'scan.text_file.empty' => const TextFileEmpty(),
        'scan.text_file.characters' => const TextFileCharacters(),
        'scan.text_file.too_long' => const TextFileTooLong(),
        'scan.text_file.table' => const TextFileTable(),
        final code => PdfUnexpected(code),
      });
    }
  }
}
