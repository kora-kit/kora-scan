import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/document_facts.dart';
import 'package:brick_scan/features/document_view/domain/document_view_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';

class MemoryDocumentViewRepository implements DocumentViewRepository {
  new({Map<String, DocumentFacts>? facts}) : known = facts ?? {};

  final Map<String, DocumentFacts> known;
  final Map<String, String?> moved = {};

  @override
  Future<Result<DocumentFacts, DocumentFailure>> facts(
    String documentId,
  ) async => switch (known[documentId]) {
    final facts? => Ok(facts),
    null => const Err(DocumentNotFound()),
  };

  @override
  Future<Result<void, DocumentFailure>> move(
    String documentId,
    String? folderId,
  ) async {
    moved[documentId] = folderId;
    return const Ok(null);
  }
}
