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

enum ExportPhase { idle, running, overTarget, sharing, done }

@freezed
abstract class ExportState with _$ExportState {
  const factory({
    @Default(ExportPhase.idle) ExportPhase phase,
    @Default(0) int done,
    @Default(0) int total,
    @Default(false) bool cancelling,
    int? ticket,
    ExportFailure? failure,
    int? smallestBytes,
    int? targetBytes,
  }) = _ExportState;
}

@riverpod
class ExportController extends _$ExportController {
  @override
  ExportState build(String documentId) => const ExportState();

  ({List<String> paths, String mimeType, String folder})? _held;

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
    var holding = false;
    try {
      final result = await _run(ticket, title, request, folder);
      unawaited(watching.cancel());
      switch (result) {
        case Ok(value: (final paths, final mimeType, final smallest?)):
          holding = true;
          _held = (paths: paths, mimeType: mimeType, folder: folder);
          state = ExportState(
            phase: ExportPhase.overTarget,
            smallestBytes: smallest,
            targetBytes: switch (request) {
              PdfExport(:final targetBytes) => targetBytes,
              ImagesExport() || TextExport() => null,
            },
          );
        case Ok(value: (final paths, final mimeType, null)):
          await _share(paths, mimeType);
        case Err(failure: ExportCancelled()):
          state = const ExportState();
        case Err(:final failure):
          state = ExportState(failure: failure);
      }
    } finally {
      unawaited(watching.cancel());
      if (!holding) await target.release(folder);
    }
  }

  Future<void> shareSmallest() async {
    final held = _held;
    if (held == null || state.phase != ExportPhase.overTarget) return;
    _held = null;
    try {
      await _share(held.paths, held.mimeType);
    } finally {
      await ref.read(exportTargetProvider).release(held.folder);
    }
  }

  Future<void> dropSmallest() async {
    final held = _held;
    _held = null;
    state = const ExportState();
    if (held != null) await ref.read(exportTargetProvider).release(held.folder);
  }

  Future<void> _share(List<String> paths, String mimeType) async {
    state = state.copyWith(phase: ExportPhase.sharing);
    await ref.read(exportTargetProvider).share(paths, mimeType: mimeType);
    state = state.copyWith(phase: ExportPhase.done);
  }

  Future<Result<(List<String>, String, int?), ExportFailure>> _run(
    int ticket,
    String title,
    ExportRequest request,
    String folder,
  ) async {
    final repository = ref.read(exportRepositoryProvider);
    switch (request) {
      case PdfExport(
        :final paper,
        :final targetBytes,
        :final password,
        :final watermark,
        :final markings,
      ):
        final path = '$folder/${exportFileName(title, 'pdf')}';
        final result = await repository.exportPdf(
          ticket: ticket,
          documentId: documentId,
          paper: paper,
          destination: path,
          targetBytes: targetBytes,
          password: password,
          watermark: watermark,
          markings: markings,
        );
        return switch (result) {
          Ok(:final value) => Ok((
            [path],
            pdfMimeType,
            value.overTarget ? value.byteSize : null,
          )),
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
          Ok(value: final paths) => Ok((paths, format.mimeType, null)),
          Err(:final failure) => Err(failure),
        };
      case TextExport(:final kind, :final pageMarker, :final withImages):
        final path = '$folder/${exportFileName(title, kind.extension)}';
        final result = await repository.exportText(
          ticket: ticket,
          documentId: documentId,
          kind: kind,
          destination: path,
          pageMarker: pageMarker,
          withImages: withImages,
        );
        return switch (result) {
          Ok() => Ok(([path], kind.mimeType, null)),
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
