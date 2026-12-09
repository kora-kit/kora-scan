import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/data/document_view_providers.dart';
import 'package:brick_scan/features/document_view/domain/document_facts.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_facts_controller.g.dart';

@riverpod
Future<Result<DocumentFacts, DocumentFailure>> documentFacts(
  Ref ref,
  String documentId,
) => ref.watch(documentViewRepositoryProvider).facts(documentId);

@riverpod
Future<String?> folderName(Ref ref, String? folderId) async {
  if (folderId == null) return null;
  final folders = await ref.watch(vaultRepositoryProvider).listFolders();
  return switch (folders) {
    Ok(:final value) => [
      for (final folder in value)
        if (folder.id == folderId) folder.name,
    ].firstOrNull,
    Err() => null,
  };
}
