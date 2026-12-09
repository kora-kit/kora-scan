import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/pdf_import/data/pdf_import_providers.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_failure.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_repository.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_title.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pdf_import_controller.g.dart';

typedef PdfImportSummary = ({
  List<ScanDocument> imported,
  List<({String name, PdfImportFailure failure})> refused,
});

@Riverpod(keepAlive: true)
class PdfImportController extends _$PdfImportController {
  @override
  bool build(String? folderId) => false;

  Future<PdfImportSummary?> importPdfs(String untitled) =>
      _import(ref.read(pdfFileSourceProvider), untitled);

  Future<PdfImportSummary?> importTextFiles(String untitled) =>
      _import(ref.read(textFileSourceProvider), untitled);

  Future<PdfImportSummary?> _import(
    PdfFileSource source,
    String untitled,
  ) async {
    if (state) return null;
    final picked = await source.pickPdfs();
    if (picked.isEmpty) return null;
    state = true;
    final imported = <ScanDocument>[];
    final refused = <({String name, PdfImportFailure failure})>[];
    try {
      for (final file in picked) {
        final result = await ref
            .read(pdfImportRepositoryProvider)
            .importPdf(
              path: file.path,
              folderId: folderId,
              title: pdfTitle(file.name, untitled),
            );
        switch (result) {
          case Ok(:final value):
            imported.add(value);
          case Err(:final failure):
            refused.add((name: file.name, failure: failure));
        }
      }
    } finally {
      await source.discardPicked();
      state = false;
    }
    ref.invalidate(folderDocumentsControllerProvider(folderId));
    return (imported: imported, refused: refused);
  }
}
