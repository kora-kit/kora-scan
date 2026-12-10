import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/document_view/domain/document_facts.dart';
import 'package:kora_scan/features/documents/domain/document_failure.dart';

abstract interface class DocumentViewRepository {
  Future<Result<DocumentFacts, DocumentFailure>> facts(String documentId);

  Future<Result<void, DocumentFailure>> move(
    String documentId,
    String? folderId,
  );
}
