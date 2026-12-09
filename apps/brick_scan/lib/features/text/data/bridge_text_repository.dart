import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/domain/text_repository.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pollEvery = Duration(milliseconds: 150);
const _languages = ['en', 'fr'];

class BridgeTextRepository implements TextRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<int> newTicket() async => (await _engine()).newTicket().toInt();

  @override
  Stream<TextProgress> watch(int ticket) async* {
    final engine = await _engine();
    await for (final _ in Stream<void>.periodic(_pollEvery)) {
      final step = engine.ticketProgress(ticket: BigInt.from(ticket));
      if (step == null) return;
      yield (done: step.done.toInt(), total: step.total.toInt());
    }
  }

  @override
  Future<void> cancel(int ticket) async {
    (await _engine()).cancelTicket(ticket: BigInt.from(ticket));
  }

  @override
  Future<Result<TextSummary, TextFailure>> recognise({
    required int ticket,
    required String documentId,
    required bool stoppedToo,
  }) => _guard(() async {
    final engine = await _engine();
    final pages = stoppedToo
        ? await engine.resumeText(
            ticket: BigInt.from(ticket),
            documentId: documentId,
            languages: _languages,
          )
        : await engine.recogniseText(
            ticket: BigInt.from(ticket),
            documentId: documentId,
            languages: _languages,
          );
    return _summary(pages);
  });

  @override
  Future<Result<void, TextFailure>> stop(String documentId) => _guard(() async {
    await (await _engine()).stopText(documentId: documentId);
  });

  @override
  Future<Result<void, TextFailure>> retryPage(String pageId) =>
      _guard(() async => await (await _engine()).retryPageText(pageId: pageId));

  @override
  Future<Result<TextSummary, TextFailure>> status(String documentId) => _guard(
    () async =>
        _summary(await (await _engine()).textStatus(documentId: documentId)),
  );

  @override
  Future<Result<List<String>, TextFailure>> pending() =>
      _guard(() async => await (await _engine()).pendingText());

  @override
  Future<Result<List<SearchHit>, TextFailure>> search(
    String query, {
    String? folderId,
  }) => _guard(() async {
    final hits = await (await _engine()).searchText(
      query: query,
      folderId: folderId,
    );
    return [
      for (final hit in hits)
        (
          document: BridgeDocumentRepository.documentFromRust(hit.document),
          titleMarks: _marks(hit.titleMarks),
          pageIds: hit.pageIds,
          excerpt: hit.excerpt,
          excerptMarks: _marks(hit.excerptMarks),
        ),
    ];
  });

  static List<MarkedRange> _marks(List<rust.ScanMarkedRange> marks) => [
    for (final mark in marks) (start: mark.start, length: mark.length),
  ];

  static TextSummary _summary(List<rust.ScanPageTextState> pages) =>
      TextSummary([
        for (final page in pages)
          (
            pageId: page.pageId,
            state: switch (page.state) {
              'queued' => PageTextState.queued,
              'running' => PageTextState.running,
              'done' => PageTextState.done,
              'stopped' => PageTextState.stopped,
              'failed' => PageTextState.failed,
              _ => PageTextState.none,
            },
          ),
      ]);

  Future<Result<T, TextFailure>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'command.cancelled' => const TextCancelled(),
        'scan.job.busy' => const TextBusy(),
        'scan.document.not_found' => const TextDocumentMissing(),
        'scan.text.unsupported_language' => const TextUnsupportedLanguage(),
        final code => TextUnexpected(code),
      });
    }
  }
}
