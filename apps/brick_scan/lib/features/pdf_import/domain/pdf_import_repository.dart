import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';

typedef PickedPdf = ({String path, String name});

abstract interface class PdfImportRepository {
  Future<Result<ScanDocument, PdfImportFailure>> importPdf({
    required String path,
    required String? folderId,
    required String title,
  });
}

abstract interface class PdfFileSource {
  Future<List<PickedPdf>> pickPdfs();

  Future<void> discardPicked();
}
