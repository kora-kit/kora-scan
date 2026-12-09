import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/domain/combine_failure.dart';
import 'package:brick_scan/features/combine/domain/combine_repository.dart';
import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pollEvery = Duration(milliseconds: 150);

class BridgeCombineRepository implements CombineRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<void> setUnlocked({required bool unlocked}) async {
    await (await _engine()).setUnlocked(granted: unlocked);
  }

  @override
  Future<int> newTicket() async => (await _engine()).newTicket().toInt();

  @override
  Stream<CombineProgress> watch(int ticket) async* {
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
  Future<Result<List<PageRange>, CombineFailure>> parseRanges(
    String text,
    int pageCount,
  ) async {
    final engine = await _engine();
    return await _guard(
      () async => [
        for (final range in engine.parsePageRanges(
          text: text,
          pageCount: pageCount,
        ))
          (first: range.first, last: range.last),
      ],
    );
  }

  @override
  Future<Result<ScanDocument, CombineFailure>> merge({
    required int ticket,
    required List<String> documentIds,
    required String? folderId,
    required String title,
  }) => _guard(() async {
    final merged = await (await _engine()).mergeDocuments(
      ticket: BigInt.from(ticket),
      documentIds: documentIds,
      folderId: folderId,
      title: title,
    );
    return BridgeDocumentRepository.documentFromRust(merged);
  });

  @override
  Future<Result<List<ScanDocument>, CombineFailure>> split({
    required int ticket,
    required String documentId,
    required List<SplitPart> parts,
  }) => _guard(() async {
    final made = await (await _engine()).splitDocument(
      ticket: BigInt.from(ticket),
      documentId: documentId,
      parts: [
        for (final part in parts)
          rust.ScanSplitPart(
            first: part.range.first,
            last: part.range.last,
            title: part.title,
          ),
      ],
    );
    return made.map(BridgeDocumentRepository.documentFromRust).toList();
  });

  Future<Result<T, CombineFailure>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'scan.unlock.needed' => const CombineNeedsUnlock(),
        'command.cancelled' => const CombineCancelled(),
        'scan.document.not_found' ||
        'scan.pdf.too_few_documents' => const CombineDocumentMissing(),
        'scan.image.not_found' ||
        'scan.image.damaged' => const CombinePageUnreadable(),
        'scan.document.too_many_pages' => const CombineTooManyPages(),
        'scan.pdf.invalid_range' => const CombineInvalidRange(),
        'scan.document.invalid_title' => const CombineInvalidTitle(),
        final code => CombineUnexpected(code),
      });
    }
  }
}
