import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/print/data/print_providers.dart';
import 'package:brick_scan/features/print/domain/page_printer.dart';
import 'package:brick_scan/features/print/domain/print_failure.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'print_controller.freezed.dart';
part 'print_controller.g.dart';

enum PrintPhase { idle, preparing, finished, failed }

@freezed
abstract class PrintState with _$PrintState {
  const factory({
    @Default(PrintPhase.idle) PrintPhase phase,
    @Default(0) int done,
    @Default(0) int total,
    @Default(false) bool cancelling,
    @Default(false) bool sent,
    int? ticket,
    PrintFailure? failure,
  }) = _PrintState;
}

@riverpod
class PrintController extends _$PrintController {
  @override
  PrintState build(String documentId) => const PrintState();

  Future<void> start({required ExportPaper paper, required String name}) async {
    if (state.phase == PrintPhase.preparing) return;
    final repository = ref.read(printRepositoryProvider);
    final ticket = await repository.newTicket();
    state = PrintState(phase: PrintPhase.preparing, ticket: ticket);
    final watching = repository.watch(ticket).listen((step) {
      if (state.phase == PrintPhase.preparing) {
        state = state.copyWith(done: step.done, total: step.total);
      }
    });
    final prepared = await repository.prepare(
      ticket: ticket,
      documentId: documentId,
      paper: paper,
    );
    unawaited(watching.cancel());
    final taken = switch (prepared) {
      Ok(:final value) => await repository.take(value),
      Err(:final failure) => Err<Never, PrintFailure>(failure),
    };
    switch (taken) {
      case Err(failure: PrintCancelled()):
        state = const PrintState(phase: PrintPhase.finished);
      case Err(:final failure):
        state = PrintState(phase: PrintPhase.failed, failure: failure);
      case Ok(:final value):
        final answer = await ref
            .read(pagePrinterProvider)
            .print(value, name: name);
        state = switch (answer) {
          PrintHandOff.unavailable => const PrintState(
            phase: PrintPhase.failed,
            failure: PrintUnavailable(),
          ),
          PrintHandOff.sent => const PrintState(
            phase: PrintPhase.finished,
            sent: true,
          ),
          PrintHandOff.dismissed => const PrintState(
            phase: PrintPhase.finished,
          ),
        };
    }
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != PrintPhase.preparing) return;
    state = state.copyWith(cancelling: true);
    await ref.read(printRepositoryProvider).cancel(ticket);
  }
}
