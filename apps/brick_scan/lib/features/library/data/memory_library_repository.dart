import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/library/domain/library_failure.dart';
import 'package:brick_scan/features/library/domain/library_repository.dart';
import 'package:brick_scan/features/trash/data/memory_trash_repository.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';

class MemoryLibraryRepository implements LibraryRepository {
  new({
    required this.documents,
    required this.trash,
    this.folders = const {},
    this.failure,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  final DateTime Function() clock;

  final MemoryDocumentRepository documents;
  final MemoryTrashRepository trash;
  final Set<String> folders;
  LibraryFailure? failure;

  @override
  Future<Result<List<MovedDocument>, LibraryFailure>> moveDocuments(
    List<String> ids,
    String? folderId,
  ) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    if (folderId != null && !folders.contains(folderId)) {
      return const Err(LibraryFolderMissing());
    }
    final found = [for (final id in ids) documents.documentById(id)];
    if (found.contains(null)) return const Err(LibraryDocumentMissing());
    final moved = <MovedDocument>[];
    for (final document in found.nonNulls) {
      moved.add((id: document.id, previousFolderId: document.folderId));
      documents.place(document.copyWith(folderId: folderId));
    }
    return Ok(moved);
  }

  @override
  Future<Result<int, LibraryFailure>> deleteDocuments(List<String> ids) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    if (ids.any((id) => documents.documentById(id) == null)) {
      return const Err(LibraryDocumentMissing());
    }
    for (final id in ids) {
      final document = documents.takeDocument(id);
      if (document != null) {
        trash.hold((document: document, daysLeft: keepDeletedDays));
      }
    }
    return Ok(ids.length);
  }

  @override
  Future<Result<List<RestoredDocument>, LibraryFailure>> restoreDocuments(
    List<String> ids,
  ) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    if (!ids.every(trash.holds)) return const Err(LibraryDocumentMissing());
    final restored = <RestoredDocument>[];
    for (final id in ids) {
      if (await trash.restore(id) case Ok(:final value)) {
        documents.place(value.document);
        restored.add((
          id: id,
          folderId: value.document.folderId,
          folderMissing: value.folderMissing,
        ));
      }
    }
    return Ok(restored);
  }

  @override
  Future<Result<List<PinState>, LibraryFailure>> pinDocuments(
    List<String> ids, {
    required bool pinned,
  }) {
    final at = clock();
    return restorePins([
      for (final id in ids)
        (
          id: id,
          pinnedAt: pinned ? documents.documentById(id)?.pinnedAt ?? at : null,
        ),
    ]);
  }

  @override
  Future<Result<List<PinState>, LibraryFailure>> restorePins(
    List<PinState> states,
  ) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    final found = [for (final s in states) documents.documentById(s.id)];
    if (found.contains(null)) return const Err(LibraryDocumentMissing());
    final previous = <PinState>[];
    for (final (index, document) in found.nonNulls.indexed) {
      previous.add((id: document.id, pinnedAt: document.pinnedAt));
      documents.place(document.copyWith(pinnedAt: states[index].pinnedAt));
    }
    return Ok(previous);
  }

  @override
  Future<Result<Uint8List, LibraryFailure>> thumbnail(String documentId) async {
    if (documents.documentById(documentId) == null) {
      return const Err(LibraryDocumentMissing());
    }
    return Ok(MemoryDocumentRepository.blankPage);
  }
}
