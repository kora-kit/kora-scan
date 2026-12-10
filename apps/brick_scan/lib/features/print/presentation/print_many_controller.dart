import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/print/data/print_providers.dart';
import 'package:brick_scan/features/print/domain/page_printer.dart';
import 'package:brick_scan/features/print/domain/print_failure.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'print_many_controller.freezed.dart';
part 'print_many_controller.g.dart';

enum PrintManyPhase { idle, preparing, finished, failed }

typedef PrintItem = ({String id, String title});

@freezed
abstract class PrintManyState with _$PrintManyState {
  const factory({
    @Default(PrintManyPhase.idle) PrintManyPhase phase,
    @Default(0) int index,
    @Default(0) int count,
    @Default(0) int done,
    @Default(0) int total,
    @Default(0) int sent,
    @Default(false) bool cancelling,
    int? ticket,
    PrintFailure? failure,
    String? failedTitle,
  }) = _PrintManyState;
}

@riverpod
class PrintManyController extends _$PrintManyController {
  @override
  PrintManyState build() => const PrintManyState();

  Future<void> start({
    required ExportPaper paper,
    required List<PrintItem> documents,
  }) async {
    if (state.phase == PrintManyPhase.preparing) return;
    final repository = ref.read(printRepositoryProvider);
    final printer = ref.read(pagePrinterProvider);
    final count = documents.length;
    var sent = 0;
    for (final (index, document) in documents.indexed) {
      final ticket = await repository.newTicket();
      if (!ref.mounted) return;
      state = PrintManyState(
        phase: PrintManyPhase.preparing,
        index: index,
        count: count,
        sent: sent,
        ticket: ticket,
      );
      final watching = repository.watch(ticket).listen((step) {
        if (ref.mounted && state.ticket == ticket) {
          state = state.copyWith(done: step.done, total: step.total);
        }
      });
      final prepared = await repository.prepare(
        ticket: ticket,
        documentId: document.id,
        paper: paper,
      );
      unawaited(watching.cancel());
      final taken = switch (prepared) {
        Ok(:final value) => await repository.take(value),
        Err(:final failure) => Err<Never, PrintFailure>(failure),
      };
      if (!ref.mounted) return;
      final PrintFailure? failure;
      switch (taken) {
        case Err(failure: PrintCancelled()):
          return _finish(count, sent);
        case Err(failure: final refused):
          failure = refused;
        case Ok(:final value):
          final answer = await printer.print(value, name: document.title);
          if (!ref.mounted) return;
          switch (answer) {
            case PrintHandOff.dismissed:
              return _finish(count, sent);
            case PrintHandOff.unavailable:
              failure = const PrintUnavailable();
            case PrintHandOff.sent:
              failure = null;
              sent++;
          }
      }
      if (failure != null) {
        state = PrintManyState(
          phase: PrintManyPhase.failed,
          index: index,
          count: count,
          sent: sent,
          failure: failure,
          failedTitle: document.title,
        );
        return;
      }
    }
    _finish(count, sent);
  }

  void _finish(int count, int sent) => state = PrintManyState(
    phase: PrintManyPhase.finished,
    count: count,
    sent: sent,
  );

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != PrintManyPhase.preparing) return;
    state = state.copyWith(cancelling: true);
    await ref.read(printRepositoryProvider).cancel(ticket);
  }
}
