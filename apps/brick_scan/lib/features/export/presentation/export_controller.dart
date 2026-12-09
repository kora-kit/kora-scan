import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_file_name.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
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

  Future<void> export({
    required String title,
    required ExportRequest request,
  }) async {
    if (state.phase == ExportPhase.running ||
        state.phase == ExportPhase.sharing) {
      return;
    }
    final repository = ref.read(exportRepositoryProvider);
    final target = ref.read(exportTargetProvider);
    final ticket = await repository.newTicket();
    state = ExportState(phase: ExportPhase.running, ticket: ticket);
    final folder = await target.reserveFolder();
    final watching = repository.watch(ticket).listen((step) {
      if (state.phase == ExportPhase.running) {
        state = state.copyWith(done: step.done, total: step.total);
      }
    });
    try {
      final result = await _run(ticket, title, request, folder);
      unawaited(watching.cancel());
      switch (result) {
        case Ok(value: (final paths, final mimeType)):
          state = state.copyWith(phase: ExportPhase.sharing);
          await target.share(paths, mimeType: mimeType);
          state = state.copyWith(phase: ExportPhase.done);
        case Err(failure: ExportCancelled()):
          state = const ExportState();
        case Err(:final failure):
          state = ExportState(failure: failure);
      }
    } finally {
      unawaited(watching.cancel());
      await target.release(folder);
    }
  }

  Future<Result<(List<String>, String), ExportFailure>> _run(
    int ticket,
    String title,
    ExportRequest request,
    String folder,
  ) async {
    final repository = ref.read(exportRepositoryProvider);
    switch (request) {
      case PdfExport(:final paper):
        final path = '$folder/${exportFileName(title, 'pdf')}';
        final result = await repository.exportPdf(
          ticket: ticket,
          documentId: documentId,
          paper: paper,
          destination: path,
        );
        return switch (result) {
          Ok() => Ok(([path], pdfMimeType)),
          Err(:final failure) => Err(failure),
        };
      case ImagesExport(:final format):
        final result = await repository.exportImages(
          ticket: ticket,
          documentId: documentId,
          format: format,
          folder: folder,
          baseName: exportBaseName(title),
        );
        return switch (result) {
          Ok(value: final paths) => Ok((paths, format.mimeType)),
          Err(:final failure) => Err(failure),
        };
    }
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != ExportPhase.running) return;
    state = state.copyWith(cancelling: true);
    await ref.read(exportRepositoryProvider).cancel(ticket);
  }
}
