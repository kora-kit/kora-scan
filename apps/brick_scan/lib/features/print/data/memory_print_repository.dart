import 'dart:async';
import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/print/domain/page_printer.dart';
import 'package:brick_scan/features/print/domain/print_failure.dart';
import 'package:brick_scan/features/print/domain/print_repository.dart';

class MemoryPrintRepository implements PrintRepository {
  new({this.failure, this.gate});

  PrintFailure? failure;
  Completer<void>? gate;
  final prepared = <({String documentId, ExportPaper paper})>[];
  final waiting = <String>{};
  final cancelled = <int>{};
  int _ids = 0;

  @override
  Future<int> newTicket() async => ++_ids;

  @override
  Stream<PrintProgress> watch(int ticket) => const Stream.empty();

  @override
  Future<void> cancel(int ticket) async => cancelled.add(ticket);

  @override
  Future<Result<String, PrintFailure>> prepare({
    required int ticket,
    required String documentId,
    required ExportPaper paper,
  }) async {
    await gate?.future;
    if (cancelled.contains(ticket)) return const Err(PrintCancelled());
    final refused = failure;
    if (refused != null) return Err(refused);
    prepared.add((documentId: documentId, paper: paper));
    final id = 'print${++_ids}';
    waiting.add(id);
    return Ok(id);
  }

  @override
  Future<Result<Uint8List, PrintFailure>> take(String fileId) async =>
      waiting.remove(fileId)
      ? Ok(Uint8List.fromList(fileId.codeUnits))
      : const Err(PrintNotPrepared());
}

class MemoryPagePrinter implements PagePrinter {
  new({this.answer = PrintHandOff.sent});

  PrintHandOff answer;
  final printed = <({Uint8List pdf, String name})>[];

  @override
  Future<PrintHandOff> print(Uint8List pdf, {required String name}) async {
    printed.add((pdf: pdf, name: name));
    return answer;
  }
}
