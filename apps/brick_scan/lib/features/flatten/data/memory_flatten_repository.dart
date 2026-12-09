import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/flatten/domain/flatten_failure.dart';
import 'package:brick_scan/features/flatten/domain/flatten_repository.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';

class MemoryFlattenRepository implements FlattenRepository {
  new({this.pages = const [], this.cannot = const {}});

  final List<String> pages;
  final Set<String> cannot;
  final Set<String> flattened = {};
  final Set<int> cancelled = {};
  FlattenFailure? failure;
  Completer<void>? gate;
  final _progress = StreamController<FlattenProgress>.broadcast();
  int _tickets = 0;

  void report(int done, int total) => _progress.add((done: done, total: total));

  static SignPage get _page => SignPage(
    bytes: MemoryDocumentRepository.blankPage,
    width: MemoryDocumentRepository.pageWidth,
    height: MemoryDocumentRepository.pageHeight,
  );

  @override
  Future<int> newTicket() async => ++_tickets;

  @override
  Stream<FlattenProgress> watch(int ticket) => _progress.stream;

  @override
  Future<void> cancel(int ticket) async => cancelled.add(ticket);

  @override
  Future<Result<SignPage, FlattenFailure>> current(String pageId) async =>
      Ok(_page);

  @override
  Future<Result<SignPage, FlattenFailure>> preview(String pageId) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    if (cannot.contains(pageId)) return const Err(FlattenNothingToGoBy());
    return Ok(_page);
  }

  @override
  Future<Result<void, FlattenFailure>> setPage(
    String pageId, {
    required bool on,
  }) async {
    final refused = failure;
    if (refused != null) return Err(refused);
    if (on && cannot.contains(pageId)) return const Err(FlattenNothingToGoBy());
    on ? flattened.add(pageId) : flattened.remove(pageId);
    return const Ok(null);
  }

  @override
  Future<Result<FlattenReport, FlattenFailure>> setDocument({
    required int ticket,
    required String documentId,
    required bool on,
  }) async {
    await gate?.future;
    final refused = failure;
    if (refused != null) return Err(refused);
    if (cancelled.contains(ticket)) {
      return const Ok((flattened: [], refused: [], cancelled: true));
    }
    final done = [
      for (final page in pages)
        if (!on || !cannot.contains(page)) page,
    ];
    on ? flattened.addAll(done) : flattened.clear();
    return Ok((
      flattened: done,
      refused: [
        for (final page in pages)
          if (on && cannot.contains(page)) page,
      ],
      cancelled: false,
    ));
  }
}
