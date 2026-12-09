import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_repository.dart';

class MemoryPdfImportRepository implements PdfImportRepository {
  new({this.refusals = const {}});

  final Map<String, PdfImportFailure> refusals;
  final imported = <({String path, String? folderId, String title})>[];

  @override
  Future<Result<ScanDocument, PdfImportFailure>> importPdf({
    required String path,
    required String? folderId,
    required String title,
  }) async {
    final refused = refusals[path];
    if (refused != null) return Err(refused);
    imported.add((path: path, folderId: folderId, title: title));
    return Ok(
      ScanDocument(
        id: 'pdf${imported.length}',
        folderId: folderId,
        title: title,
        pageCount: 1,
        changedAt: DateTime.utc(2026),
      ),
    );
  }
}

class MemoryPdfFileSource implements PdfFileSource {
  new(this.files);

  final List<PickedPdf> files;
  int discarded = 0;

  @override
  Future<List<PickedPdf>> pickPdfs() async => files;

  @override
  Future<void> discardPicked() async => discarded++;
}
