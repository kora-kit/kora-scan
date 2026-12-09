import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/erase/domain/erase_failure.dart';
import 'package:brick_scan/features/erase/domain/erase_repository.dart';
import 'package:brick_scan/features/erase/domain/erase_stroke.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';

class MemoryEraseRepository implements EraseRepository {
  new({Map<String, List<EraseStroke>>? saved, this.pageFailure})
    : saved = saved ?? {};

  final Map<String, List<EraseStroke>> saved;
  final List<List<EraseStroke>> previews = [];
  EraseFailure? pageFailure;
  EraseFailure? failure;

  @override
  Future<Result<List<EraseStroke>, EraseFailure>> strokes(
    String pageId,
  ) async => Ok(saved[pageId] ?? const []);

  @override
  Future<Result<SignPage, EraseFailure>> preview(
    String pageId,
    List<EraseStroke> strokes,
  ) async {
    final refused = strokes.isEmpty ? pageFailure : failure;
    if (refused != null) return Err(refused);
    previews.add(strokes);
    return Ok(
      SignPage(
        bytes: MemoryDocumentRepository.blankPage,
        width: MemoryDocumentRepository.pageWidth,
        height: MemoryDocumentRepository.pageHeight,
      ),
    );
  }

  @override
  Future<Result<void, EraseFailure>> save(
    String pageId,
    List<EraseStroke> strokes,
  ) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    saved[pageId] = strokes;
    return const Ok(null);
  }
}
