import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/domain/markup_failure.dart';
import 'package:brick_scan/features/markup/domain/markup_repository.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';

class MemoryMarkupRepository implements MarkupRepository {
  new({Map<String, List<Marking>>? pages, this.pageFailure})
    : pages = pages ?? {};

  final Map<String, List<Marking>> pages;
  MarkupFailure? pageFailure;
  MarkupFailure? failure;
  int _next = 0;

  static const palette = [
    MarkColour(
      kind: MarkingKind.pen,
      name: 'ink',
      red: 23,
      green: 28,
      blue: 51,
    ),
    MarkColour(
      kind: MarkingKind.pen,
      name: 'red',
      red: 209,
      green: 38,
      blue: 38,
    ),
    MarkColour(
      kind: MarkingKind.highlight,
      name: 'yellow',
      red: 255,
      green: 235,
      blue: 51,
    ),
    MarkColour(
      kind: MarkingKind.highlight,
      name: 'pink',
      red: 255,
      green: 153,
      blue: 204,
    ),
  ];

  List<Marking> of(String pageId) => pages[pageId] ?? const [];

  String? _pageOf(String id) {
    for (final entry in pages.entries) {
      if (entry.value.any((marking) => marking.id == id)) return entry.key;
    }
    return null;
  }

  Result<Marking, MarkupFailure> _add(String pageId, Marking marking) {
    final failure = this.failure;
    if (failure != null) return Err(failure);
    if (of(pageId).length >= maxMarkings) return const Err(MarkupTooMany());
    pages[pageId] = [...of(pageId), marking];
    return Ok(marking);
  }

  @override
  Future<List<MarkColour>> colours() async => palette;

  @override
  Future<Result<SignPage, MarkupFailure>> page(String pageId) async {
    final failure = pageFailure;
    if (failure != null) return Err(failure);
    return Ok(
      SignPage(
        bytes: MemoryDocumentRepository.blankPage,
        width: MemoryDocumentRepository.pageWidth,
        height: MemoryDocumentRepository.pageHeight,
      ),
    );
  }

  @override
  Future<Result<List<Marking>, MarkupFailure>> list(String pageId) async =>
      Ok(of(pageId));

  @override
  Future<Result<Marking, MarkupFailure>> addStroke({
    required String pageId,
    required MarkingKind kind,
    required String colour,
    required double width,
    required List<MarkPoint> points,
  }) async => _add(
    pageId,
    Marking(
      id: 'marking-${_next++}',
      kind: kind,
      colour: colour,
      width: width,
      points: points,
    ),
  );

  @override
  Future<Result<Marking, MarkupFailure>> addNote({
    required String pageId,
    required String colour,
    required MarkPoint at,
    required String text,
  }) async {
    if (text.trim().isEmpty) return const Err(MarkupInvalid());
    if (text.trim().length > maxNoteCharacters) {
      return const Err(MarkupNoteTooLong());
    }
    return _add(
      pageId,
      Marking(
        id: 'marking-${_next++}',
        kind: MarkingKind.note,
        colour: colour,
        at: at,
        note: text.trim(),
      ),
    );
  }

  @override
  Future<Result<Marking, MarkupFailure>> update(
    String id, {
    MarkPoint? moveBy,
    String? colour,
    double? width,
    String? note,
  }) async {
    final failure = this.failure;
    if (failure != null) return Err(failure);
    final pageId = _pageOf(id);
    if (pageId == null) return const Err(MarkupGone());
    if (note != null && note.trim().length > maxNoteCharacters) {
      return const Err(MarkupNoteTooLong());
    }
    final old = of(pageId).firstWhere((marking) => marking.id == id);
    MarkPoint moved(MarkPoint point) => (
      x: (point.x + (moveBy?.x ?? 0)).clamp(0.0, 1.0),
      y: (point.y + (moveBy?.y ?? 0)).clamp(0.0, 1.0),
    );
    final at = old.at;
    final changed = Marking(
      id: id,
      kind: old.kind,
      colour: colour ?? old.colour,
      width: width ?? old.width,
      points: old.points.map(moved).toList(),
      at: at == null ? null : moved(at),
      note: note?.trim() ?? old.note,
    );
    pages[pageId] = [
      for (final marking in of(pageId))
        if (marking.id == id) changed else marking,
    ];
    return Ok(changed);
  }

  @override
  Future<Result<void, MarkupFailure>> delete(String id) async {
    final pageId = _pageOf(id);
    if (pageId == null) return const Err(MarkupGone());
    pages[pageId] = of(pageId).where((marking) => marking.id != id).toList();
    return const Ok(null);
  }
}
