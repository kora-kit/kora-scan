import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/text/domain/contact_card.dart';
import 'package:brick_scan/features/text/domain/page_line.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/domain/text_repository.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pollEvery = Duration(milliseconds: 150);
const _languages = <String>[];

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
  Future<Result<TextSummary, TextFailure>> recogniseAgain({
    required int ticket,
    required String documentId,
    required List<String> languages,
  }) => _guard(() async {
    final pages = await (await _engine()).rerecogniseText(
      ticket: BigInt.from(ticket),
      documentId: documentId,
      languages: languages,
    );
    return _summary(pages);
  });

  @override
  Future<Result<List<PageLine>, TextFailure>> pageText(String pageId) =>
      _guard(() async {
        final lines = await (await _engine()).pageText(pageId: pageId);
        return [
          for (final line in lines)
            (
              text: line.text,
              unsure: line.lowConfidence,
              x: line.x,
              y: line.y,
              width: line.width,
              height: line.height,
            ),
        ];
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

  @override
  Future<Result<List<FoundLine>, TextFailure>> find(
    String documentId,
    String query,
  ) => _guard(() async {
    final lines = await (await _engine()).findText(
      documentId: documentId,
      query: query,
    );
    return [
      for (final line in lines)
        (
          pageId: line.pageId,
          text: line.text,
          x: line.x,
          y: line.y,
          width: line.width,
          height: line.height,
        ),
    ];
  });

  @override
  Future<Result<TitleIdeas, TextFailure>> suggestTitles(String documentId) =>
      _guard(() async {
        final found = await (await _engine()).suggestTitles(
          documentId: documentId,
        );
        final date = found.date;
        return (
          headings: found.headings,
          date: date == null ? null : DateTime(date.year, date.month, date.day),
        );
      });

  @override
  Future<Result<ContactCard, TextFailure>> proposeContact(String documentId) =>
      _guard(() async {
        final found = await (await _engine()).proposeContact(
          documentId: documentId,
        );
        return ContactCard(
          name: found.name,
          organisation: found.organisation,
          jobTitle: found.jobTitle,
          phones: found.phones,
          emails: found.emails,
          web: found.web,
          address: found.address,
        );
      });

  @override
  Future<Result<void, TextFailure>> writeContact(
    ContactCard contact,
    String destination,
  ) => _guard(() async {
    await (await _engine()).writeContact(
      contact: rust.ScanContact(
        name: contact.name,
        organisation: contact.organisation,
        jobTitle: contact.jobTitle,
        phones: contact.phones,
        emails: contact.emails,
        web: contact.web,
        address: contact.address,
      ),
      destination: destination,
    );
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
        'scan.text.not_recognised' => const TextNotRead(),
        'scan.contact.more_than_one_page' => const TextMoreThanOnePage(),
        'scan.contact.empty' => const TextContactEmpty(),
        'scan.export.write_failed' => const TextNotWritten(),
        final code => TextUnexpected(code),
      });
    }
  }
}
