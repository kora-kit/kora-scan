import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/document_facts.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';

abstract interface class DocumentViewRepository {
  Future<Result<DocumentFacts, DocumentFailure>> facts(String documentId);

  Future<Result<void, DocumentFailure>> move(
    String documentId,
    String? folderId,
  );
}
