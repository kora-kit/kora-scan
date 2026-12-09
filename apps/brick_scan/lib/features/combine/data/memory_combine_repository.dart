import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/domain/combine_failure.dart';
import 'package:brick_scan/features/combine/domain/combine_repository.dart';
import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';

class MemoryCombineRepository implements CombineRepository {
  new({this.failure, this.gate});

  CombineFailure? failure;
  Completer<void>? gate;
  bool unlocked = false;
  final merges = <({List<String> documentIds, String title})>[];
  final splits = <({String documentId, List<SplitPart> parts})>[];
  final cancelled = <int>{};
  final _progress = StreamController<CombineProgress>.broadcast();
  int _tickets = 0;

  void report(int done, int total) => _progress.add((done: done, total: total));

  @override
  Future<void> setUnlocked({required bool unlocked}) async =>
      this.unlocked = unlocked;

  @override
  Future<int> newTicket() async => ++_tickets;

  @override
  Stream<CombineProgress> watch(int ticket) => _progress.stream;

  @override
  Future<void> cancel(int ticket) async => cancelled.add(ticket);

  @override
  Future<Result<List<PageRange>, CombineFailure>> parseRanges(
    String text,
    int pageCount,
  ) async {
    final ranges = <PageRange>[];
    for (final part in text.split(',')) {
      final bounds = part.split('-').map((n) => int.tryParse(n.trim()));
      final first = bounds.first;
      final last = bounds.length == 2 ? bounds.last : first;
      if (bounds.length > 2 ||
          first == null ||
          last == null ||
          first < 1 ||
          first > last ||
          last > pageCount) {
        return const Err(CombineInvalidRange());
      }
      ranges.add((first: first, last: last));
    }
    return Ok(ranges);
  }

  @override
  Future<Result<ScanDocument, CombineFailure>> merge({
    required int ticket,
    required List<String> documentIds,
    required String? folderId,
    required String title,
  }) async {
    final refused = await _refusal(ticket);
    if (refused != null) return Err(refused);
    merges.add((documentIds: documentIds, title: title));
    return Ok(_document('merged', folderId, title));
  }

  @override
  Future<Result<List<ScanDocument>, CombineFailure>> split({
    required int ticket,
    required String documentId,
    required List<SplitPart> parts,
  }) async {
    final refused = await _refusal(ticket);
    if (refused != null) return Err(refused);
    splits.add((documentId: documentId, parts: parts));
    return Ok([
      for (final (index, part) in parts.indexed)
        _document('part$index', null, part.title),
    ]);
  }

  Future<CombineFailure?> _refusal(int ticket) async {
    await gate?.future;
    if (!unlocked) return const CombineNeedsUnlock();
    if (cancelled.contains(ticket)) return const CombineCancelled();
    return failure;
  }

  static ScanDocument _document(String id, String? folderId, String title) =>
      ScanDocument(
        id: id,
        folderId: folderId,
        title: title,
        pageCount: 1,
        changedAt: DateTime.utc(2026),
      );
}
