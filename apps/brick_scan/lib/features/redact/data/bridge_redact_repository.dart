import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/redact/domain/redact_box.dart';
import 'package:brick_scan/features/redact/domain/redact_failure.dart';
import 'package:brick_scan/features/redact/domain/redact_repository.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pollEvery = Duration(milliseconds: 150);

class BridgeRedactRepository implements RedactRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<int> newTicket() async => (await _engine()).newTicket().toInt();

  @override
  Stream<RedactProgress> watch(int ticket) async* {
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
  Future<Result<ScanDocument, RedactFailure>> redact({
    required int ticket,
    required String documentId,
    required List<RedactBox> boxes,
    required String title,
  }) async {
    try {
      final made = await (await _engine()).redactDocument(
        ticket: BigInt.from(ticket),
        documentId: documentId,
        boxes: [
          for (final box in boxes)
            rust.ScanRedactionBox(
              pageId: box.pageId,
              x: box.x,
              y: box.y,
              width: box.width,
              height: box.height,
            ),
        ],
        title: title,
      );
      return Ok(BridgeDocumentRepository.documentFromRust(made));
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'command.cancelled' => const RedactCancelled(),
        'scan.redact.empty' => const RedactNothingBoxed(),
        'scan.redact.out_of_page' => const RedactBoxOutOfPage(),
        'scan.redact.too_small' => const RedactBoxTooSmall(),
        'scan.document.not_found' ||
        'scan.page.not_found' => const RedactDocumentMissing(),
        'scan.image.not_found' ||
        'scan.image.damaged' ||
        'scan.page.invalid_corners' => const RedactPageUnreadable(),
        final code => RedactUnexpected(code),
      });
    }
  }
}
