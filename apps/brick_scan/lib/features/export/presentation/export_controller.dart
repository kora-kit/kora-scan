import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_file_name.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'export_controller.freezed.dart';
part 'export_controller.g.dart';

const pdfMimeType = 'application/pdf';

enum ExportPhase { idle, running, sharing, done }

@freezed
abstract class ExportState with _$ExportState {
  const factory({
    @Default(ExportPhase.idle) ExportPhase phase,
    @Default(0) int done,
    @Default(0) int total,
    @Default(false) bool cancelling,
    int? ticket,
    ExportFailure? failure,
  }) = _ExportState;
}

@riverpod
class ExportController extends _$ExportController {
  @override
  ExportState build(String documentId) => const ExportState();

  Future<void> exportPdf({
    required String title,
    required ExportPaper paper,
  }) async {
    if (state.phase == ExportPhase.running ||
        state.phase == ExportPhase.sharing) {
      return;
    }
    final repository = ref.read(exportRepositoryProvider);
    final target = ref.read(exportTargetProvider);
    final ticket = await repository.newTicket();
    state = ExportState(phase: ExportPhase.running, ticket: ticket);
    final path = await target.reserve(exportFileName(title, 'pdf'));
    final watching = repository.watch(ticket).listen((step) {
      if (state.phase == ExportPhase.running) {
        state = state.copyWith(done: step.done, total: step.total);
      }
    });
    try {
      final result = await repository.exportPdf(
        ticket: ticket,
        documentId: documentId,
        paper: paper,
        destination: path,
      );
      unawaited(watching.cancel());
      switch (result) {
        case Ok(value: final pages):
          state = state.copyWith(
            phase: ExportPhase.sharing,
            done: pages,
            total: pages,
          );
          await target.share(path, mimeType: pdfMimeType);
          state = state.copyWith(phase: ExportPhase.done);
        case Err(failure: ExportCancelled()):
          state = const ExportState();
        case Err(:final failure):
          state = ExportState(failure: failure);
      }
    } finally {
      unawaited(watching.cancel());
      await target.release(path);
    }
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != ExportPhase.running) return;
    state = state.copyWith(cancelling: true);
    await ref.read(exportRepositoryProvider).cancel(ticket);
  }
}
