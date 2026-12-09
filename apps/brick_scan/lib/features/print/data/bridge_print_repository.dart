import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/print/domain/print_failure.dart';
import 'package:brick_scan/features/print/domain/print_repository.dart';
import 'package:brick_scan/src/rust/api/engine.dart' as rust;
import 'package:brick_scan/src/rust/api/types.dart' as rust;

const _pollEvery = Duration(milliseconds: 150);

class BridgePrintRepository implements PrintRepository {
  const new(this._engine);

  final Future<rust.ScanEngine> Function() _engine;

  @override
  Future<int> newTicket() async => (await _engine()).newTicket().toInt();

  @override
  Stream<PrintProgress> watch(int ticket) async* {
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
  Future<Result<String, PrintFailure>> prepare({
    required int ticket,
    required String documentId,
    required ExportPaper paper,
  }) => _guard(() async {
    final file = await (await _engine()).preparePrint(
      ticket: BigInt.from(ticket),
      documentId: documentId,
      paper: paper.code,
    );
    return file.fileId;
  });

  @override
  Future<Result<Uint8List, PrintFailure>> take(String fileId) =>
      _guard(() async => await (await _engine()).takePrint(fileId: fileId));

  Future<Result<T, PrintFailure>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on rust.ScanFailure catch (failure) {
      return Err(switch (failure.code) {
        'command.cancelled' => const PrintCancelled(),
        'scan.document.not_found' => const PrintDocumentMissing(),
        'scan.image.not_found' ||
        'scan.image.damaged' ||
        'scan.pdf.damaged' ||
        'scan.page.invalid_corners' => const PrintPageUnreadable(),
        'scan.export.failed' ||
        'scan.print.file_not_found' => const PrintNotPrepared(),
        final code => PrintUnexpected(code),
      });
    }
  }
}
