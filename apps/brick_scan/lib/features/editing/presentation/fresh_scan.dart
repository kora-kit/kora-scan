import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/trash/data/trash_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fresh_scan.g.dart';

@riverpod
class FreshScan extends _$FreshScan {
  @override
  bool build(String documentId) => false;

  Future<bool> discard() async {
    state = true;
    final deleted = await ref
        .read(documentRepositoryProvider)
        .deleteDocument(documentId);
    final removed = switch (deleted) {
      Ok() => await ref.read(trashRepositoryProvider).remove(documentId),
      Err() => null,
    };
    ref.invalidate(folderDocumentsControllerProvider);
    state = false;
    return removed is Ok;
  }
}
