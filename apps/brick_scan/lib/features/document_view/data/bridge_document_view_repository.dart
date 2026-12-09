import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/document_facts.dart';
import 'package:brick_scan/features/document_view/domain/document_view_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

class BridgeDocumentViewRepository implements DocumentViewRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<Result<DocumentFacts, DocumentFailure>> facts(String documentId) =>
      _guard(() async {
        final engine = await _engine();
        final detail = await engine.getDocument(id: documentId);
        final info = await engine.documentInfo(documentId: documentId);
        return DocumentFacts(
          createdAt: _time(detail.document.createdAt),
          changedAt: _time(detail.document.changedAt),
          importedPdf: detail.document.importedPdf,
          storedBytes: info.storedBytes.toInt(),
          languages: info.languages,
          supportedLanguages: info.supportedLanguages,
          recogniserVersion: info.recogniserVersion,
          markings: info.markings,
        );
      });

  @override
  Future<Result<void, DocumentFailure>> move(
    String documentId,
    String? folderId,
  ) => _guard(() async {
    await (await _engine()).moveDocument(id: documentId, folderId: folderId);
  });

  static DateTime _time(int seconds) =>
      DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);

  Future<Result<T, DocumentFailure>> _guard<T>(
    Future<T> Function() call,
  ) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.document.not_found' => const DocumentNotFound(),
        'scan.folder.not_found' => const DocumentFolderNotFound(),
        final code => DocumentUnexpected(code),
      });
    }
  }
}
