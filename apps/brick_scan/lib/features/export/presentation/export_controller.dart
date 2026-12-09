import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_job.dart';
import 'package:brick_scan/features/export/domain/export_options.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/print/data/print_providers.dart';
import 'package:brick_scan/features/print/domain/page_printer.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'export_controller.freezed.dart';
part 'export_controller.g.dart';

enum ExportPhase { idle, running, overTarget, handing, done }

enum ExportResult { shared, saved, printed, noPrinter, dismissed }

@freezed
abstract class ExportState with _$ExportState {
  const factory({
    @Default(ExportPhase.idle) ExportPhase phase,
    @Default(ExportJobStep.pages) ExportJobStep step,
    @Default(0) int done,
    @Default(0) int total,
    @Default(1) int document,
    @Default(1) int documents,
    @Default(false) bool cancelling,
    ExportFailure? failure,
    int? smallestBytes,
    int? targetBytes,
    ExportResult? result,
    int? savedBytes,
  }) = _ExportState;
}

typedef _Held = ({
  List<String> paths,
  String mimeType,
  String folder,
  ExportDestination destination,
  String name,
});

@riverpod
class ExportController extends _$ExportController {
  @override
  ExportState build(String seed) => const ExportState();

  _Held? _held;
  ExportJob? _job;

  bool get _busy =>
      state.phase == ExportPhase.running || state.phase == ExportPhase.handing;

  Future<void> run({
    required List<ExportJobItem> items,
    required ExportOptions options,
    required ExportPaper paper,
    required ExportDestination destination,
    required String pageMarker,
  }) async {
    if (_busy || items.isEmpty) return;
    unawaited(ref.read(exportPreferencesProvider).write(options.format, paper));
    final target = ref.read(exportTargetProvider);
    state = ExportState(phase: ExportPhase.running, documents: items.length);
    final folder = await target.reserveFolder();
    var holding = false;
    try {
      final job = ExportJob(
        repository: ref.read(exportRepositoryProvider),
        texts: ref.read(textRepositoryProvider),
        folder: folder,
        options: options,
        paper: paper,
        pageMarker: pageMarker,
        onStep: (step, done, total, document) {
          if (state.phase != ExportPhase.running) return;
          state = state.copyWith(
            step: step,
            done: done,
            total: total,
            document: document,
          );
        },
      );
      _job = job;
      final made = await job.make(items);
      _job = null;
      switch (made) {
        case Err(failure: ExportCancelled()):
          state = const ExportState();
        case Err(:final failure):
          state = ExportState(failure: failure);
        case Ok(:final value) when value.smallest != null:
          holding = true;
          _held = (
            paths: value.paths,
            mimeType: value.mimeType,
            folder: folder,
            destination: destination,
            name: items.first.title,
          );
          state = ExportState(
            phase: ExportPhase.overTarget,
            smallestBytes: value.smallest,
            targetBytes: options.targetBytes,
          );
        case Ok(:final value):
          await _handOff(
            value.paths,
            value.mimeType,
            destination,
            items.first.title,
          );
      }
    } finally {
      if (!holding) await target.release(folder);
    }
  }

  Future<void> useSmallest() async {
    final held = _held;
    if (held == null || state.phase != ExportPhase.overTarget) return;
    _held = null;
    try {
      await _handOff(held.paths, held.mimeType, held.destination, held.name);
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

  Future<void> _handOff(
    List<String> paths,
    String mimeType,
    ExportDestination destination,
    String name,
  ) async {
    state = state.copyWith(phase: ExportPhase.handing);
    final target = ref.read(exportTargetProvider);
    switch (destination) {
      case ExportDestination.share:
        final shared = await target.share(paths, mimeType: mimeType);
        _finish(
          shared == ShareOutcome.sent
              ? ExportResult.shared
              : ExportResult.dismissed,
        );
      case ExportDestination.save:
        switch (await target.save(paths, mimeType: mimeType)) {
          case SavedFiles(:final bytes):
            _finish(ExportResult.saved, bytes: bytes);
          case SaveDismissed():
            state = const ExportState();
          case SaveRefused():
            state = const ExportState(failure: ExportNotWritten());
        }
      case ExportDestination.print:
        final bytes = await target.read(paths.single);
        final handed = await ref
            .read(pagePrinterProvider)
            .print(bytes, name: name);
        _finish(switch (handed) {
          PrintHandOff.sent => ExportResult.printed,
          PrintHandOff.dismissed => ExportResult.dismissed,
          PrintHandOff.unavailable => ExportResult.noPrinter,
        });
    }
  }

  void _finish(ExportResult result, {int? bytes}) => state = state.copyWith(
    phase: ExportPhase.done,
    result: result,
    savedBytes: bytes,
  );

  Future<void> cancel() async {
    if (state.phase != ExportPhase.running) return;
    state = state.copyWith(cancelling: true);
    await _job?.cancel();
  }

  void acknowledge() => state = const ExportState();
}
