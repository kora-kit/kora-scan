import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/text/domain/contact_card.dart';
import 'package:brick_scan/features/text/domain/page_line.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/domain/text_repository.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';

class MemoryTextRepository implements TextRepository {
  new({
    Map<String, List<PageTextState>>? documents,
    this.hits = const [],
    this.ideas = (headings: const [], date: null),
    this.proposal,
    this.found = const [],
    Map<String, List<PageLine>>? lines,
  }) : documents = documents ?? {},
       lines = lines ?? {};

  final Map<String, List<PageLine>> lines;
  final List<({String documentId, List<String> languages})> again = [];

  final TitleIdeas ideas;
  final ContactCard? proposal;
  final List<FoundLine> found;
  final List<({ContactCard contact, String destination})> written = [];

  final Map<String, List<PageTextState>> documents;
  final List<SearchHit> hits;
  final List<String> recognised = [];
  final List<({String query, String? folderId})> searches = [];
  final Set<int> cancelled = {};
  TextFailure? failure;
  Completer<void>? gate;
  final _progress = StreamController<TextProgress>.broadcast();
  int _next = 0;

  void report(int done, int total) => _progress.add((done: done, total: total));

  TextSummary _summary(String documentId) => TextSummary([
    for (final (index, state) in (documents[documentId] ?? []).indexed)
      (pageId: '$documentId-$index', state: state),
  ]);

  @override
  Future<int> newTicket() async => ++_next;

  @override
  Stream<TextProgress> watch(int ticket) => _progress.stream;

  @override
  Future<void> cancel(int ticket) async => cancelled.add(ticket);

  @override
  Future<Result<TextSummary, TextFailure>> recognise({
    required int ticket,
    required String documentId,
    required bool stoppedToo,
  }) async {
    final failure = this.failure;
    if (failure != null) return Err(failure);
    final pages = documents[documentId];
    if (pages == null) return const Err(TextDocumentMissing());
    recognised.add(documentId);
    bool waits(PageTextState state) =>
        state == PageTextState.none ||
        state == PageTextState.queued ||
        state == PageTextState.running ||
        (stoppedToo && state == PageTextState.stopped);
    documents[documentId] = pages
        .map((state) => waits(state) ? PageTextState.running : state)
        .toList();
    await gate?.future;
    final stopped = cancelled.contains(ticket);
    final ended = stopped ? PageTextState.stopped : PageTextState.done;
    documents[documentId] = documents[documentId]!
        .map((state) => state == PageTextState.running ? ended : state)
        .toList();
    return stopped ? const Err(TextCancelled()) : Ok(_summary(documentId));
  }

  @override
  Future<Result<TextSummary, TextFailure>> recogniseAgain({
    required int ticket,
    required String documentId,
    required List<String> languages,
  }) async {
    final failure = this.failure;
    if (failure != null) return Err(failure);
    final pages = documents[documentId];
    if (pages == null) return const Err(TextDocumentMissing());
    again.add((documentId: documentId, languages: languages));
    documents[documentId] = [for (final _ in pages) PageTextState.done];
    return Ok(_summary(documentId));
  }

  @override
  Future<Result<List<PageLine>, TextFailure>> pageText(String pageId) async =>
      switch (lines[pageId]) {
        final found? => Ok(found),
        null => const Err(TextNotRead()),
      };

  @override
  Future<Result<void, TextFailure>> stop(String documentId) async {
    documents[documentId] = (documents[documentId] ?? [])
        .map(
          (state) =>
              state == PageTextState.queued ? PageTextState.stopped : state,
        )
        .toList();
    return const Ok(null);
  }

  @override
  Future<Result<void, TextFailure>> retryPage(String pageId) async {
    final split = pageId.lastIndexOf('-');
    final pages = documents[pageId.substring(0, split)];
    pages?[int.parse(pageId.substring(split + 1))] = PageTextState.none;
    return const Ok(null);
  }

  @override
  Future<Result<TextSummary, TextFailure>> status(String documentId) async {
    if (!documents.containsKey(documentId)) {
      return const Err(TextDocumentMissing());
    }
    return Ok(_summary(documentId));
  }

  @override
  Future<Result<List<String>, TextFailure>> pending() async => Ok([
    for (final MapEntry(:key, :value) in documents.entries)
      if (value.any(
        (state) =>
            state == PageTextState.none ||
            state == PageTextState.queued ||
            state == PageTextState.running,
      ))
        key,
  ]);

  @override
  Future<Result<List<SearchHit>, TextFailure>> search(
    String query, {
    String? folderId,
  }) async {
    searches.add((query: query, folderId: folderId));
    final failure = this.failure;
    if (failure != null) return Err(failure);
    return Ok([
      for (final hit in hits)
        if (folderId == null || hit.document.folderId == folderId) hit,
    ]);
  }

  @override
  Future<Result<List<FoundLine>, TextFailure>> find(
    String documentId,
    String query,
  ) async {
    final failure = this.failure;
    return failure == null ? Ok(found) : Err(failure);
  }

  @override
  Future<Result<TitleIdeas, TextFailure>> suggestTitles(
    String documentId,
  ) async => Ok(ideas);

  @override
  Future<Result<ContactCard, TextFailure>> proposeContact(
    String documentId,
  ) async {
    final proposal = this.proposal;
    return proposal == null ? const Err(TextNotRead()) : Ok(proposal);
  }

  @override
  Future<Result<void, TextFailure>> writeContact(
    ContactCard contact,
    String destination,
  ) async {
    final failure = this.failure;
    if (failure != null) return Err(failure);
    written.add((contact: contact, destination: destination));
    return const Ok(null);
  }
}
