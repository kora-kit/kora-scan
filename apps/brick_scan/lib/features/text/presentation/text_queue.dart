import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/library/data/library_providers.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'text_queue.g.dart';

typedef TextRun = ({String documentId, int done, int total});

@Riverpod(keepAlive: true)
class TextQueue extends _$TextQueue {
  final _waiting =
      <({String documentId, bool stoppedToo, List<String>? again})>[];
  int? _ticket;
  bool _draining = false;

  @override
  TextRun? build() => null;

  bool waits(String documentId) =>
      _waiting.any((entry) => entry.documentId == documentId);

  Future<void> resumePending() async {
    try {
      final automatic = await ref
          .read(libraryPreferencesProvider)
          .readsAutomatically();
      if (!automatic) return;
      final pending = await ref.read(textRepositoryProvider).pending();
      if (pending case Ok(:final value)) {
        value.forEach(_add);
        await _drain();
      }
    } on Exception {
      return;
    }
  }

  Future<void> read(String documentId) async {
    _add(documentId, stoppedToo: true);
    await _drain();
  }

  Future<void> readAgain(String documentId, List<String> languages) async {
    _waiting.removeWhere((entry) => entry.documentId == documentId);
    if (state?.documentId == documentId) return;
    _waiting.add((documentId: documentId, stoppedToo: true, again: languages));
    await _drain();
  }

  Future<void> retry(String documentId, List<String> pageIds) async {
    final repository = ref.read(textRepositoryProvider);
    for (final pageId in pageIds) {
      await repository.retryPage(pageId);
    }
    await read(documentId);
  }

  Future<void> stop(String documentId) async {
    final repository = ref.read(textRepositoryProvider);
    _waiting.removeWhere((entry) => entry.documentId == documentId);
    final ticket = _ticket;
    await repository.stop(documentId);
    if (state?.documentId == documentId && ticket != null) {
      await repository.cancel(ticket);
    }
  }

  void _add(String documentId, {bool stoppedToo = false}) {
    if (state?.documentId == documentId || waits(documentId)) return;
    _waiting.add((documentId: documentId, stoppedToo: stoppedToo, again: null));
  }

  Future<void> _drain() async {
    if (_draining) return;
    _draining = true;
    try {
      while (_waiting.isNotEmpty) {
        final next = _waiting.removeAt(0);
        final result = await _run(next.documentId, next.stoppedToo, next.again);
        if (result case Err(failure: TextBusy())) {
          _waiting.clear();
        }
      }
    } on Exception {
      _waiting.clear();
    } finally {
      _draining = false;
      _ticket = null;
      state = null;
    }
  }

  Future<Result<TextSummary, TextFailure>> _run(
    String documentId,
    bool stoppedToo,
    List<String>? again,
  ) async {
    final repository = ref.read(textRepositoryProvider);
    final ticket = await repository.newTicket();
    _ticket = ticket;
    state = (documentId: documentId, done: 0, total: 0);
    final progress = repository.watch(ticket).listen((step) {
      state = (documentId: documentId, done: step.done, total: step.total);
    });
    try {
      return await switch (again) {
        final languages? => repository.recogniseAgain(
          ticket: ticket,
          documentId: documentId,
          languages: languages,
        ),
        null => repository.recognise(
          ticket: ticket,
          documentId: documentId,
          stoppedToo: stoppedToo,
        ),
      };
    } finally {
      unawaited(progress.cancel());
    }
  }
}
