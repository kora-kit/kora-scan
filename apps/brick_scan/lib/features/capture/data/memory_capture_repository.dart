import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/capture_repository.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';

class MemoryCaptureRepository implements CaptureRepository {
  new({this.unreadablePaths = const {}});

  final Set<String> unreadablePaths;
  final Set<String> held = {};
  final List<({String title, List<String> fileIds})> finished = [];
  int _next = 0;

  @override
  Future<Result<CapturedPage, CaptureFailure>> store(String imagePath) async {
    if (unreadablePaths.contains(imagePath)) {
      return const Err(CaptureUnreadable());
    }
    final id = 'capture-${_next++}';
    held.add(id);
    return Ok(CapturedPage(fileId: id, detected: null));
  }

  @override
  Future<Result<Uint8List, CaptureFailure>> preview(
    String fileId,
    int maxSide,
  ) async => held.contains(fileId)
      ? Ok(MemoryDocumentRepository.blankPage)
      : const Err(CaptureNotFound());

  @override
  Future<Result<void, CaptureFailure>> discard(List<String> fileIds) async {
    if (!fileIds.every(held.contains)) return const Err(CaptureNotFound());
    held.removeAll(fileIds);
    return const Ok(null);
  }

  @override
  Future<Result<String, CaptureFailure>> finish({
    required String? folderId,
    required String title,
    required List<CapturedPage> pages,
  }) async {
    final ids = [for (final page in pages) page.fileId];
    if (ids.isEmpty || !ids.every(held.contains)) {
      return const Err(CaptureNotFound());
    }
    held.removeAll(ids);
    finished.add((title: title, fileIds: ids));
    return Ok('document-${finished.length}');
  }
}
