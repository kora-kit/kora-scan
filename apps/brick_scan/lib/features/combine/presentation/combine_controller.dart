import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/data/combine_providers.dart';
import 'package:brick_scan/features/combine/domain/combine_failure.dart';
import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/unlock/data/unlock_providers.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'combine_controller.freezed.dart';
part 'combine_controller.g.dart';

enum CombinePhase { idle, running, done }

@freezed
abstract class CombineState with _$CombineState {
  const factory({
    @Default(CombinePhase.idle) CombinePhase phase,
    @Default(0) int done,
    @Default(0) int total,
    @Default(false) bool cancelling,
    @Default(0) int created,
    int? ticket,
    CombineFailure? failure,
  }) = _CombineState;
}

@riverpod
class CombineController extends _$CombineController {
  @override
  CombineState build(String documentId) => const CombineState();

  Future<void> merge({
    required List<String> otherIds,
    required String? folderId,
    required String title,
  }) => _run((ticket) async {
    final result = await ref
        .read(combineRepositoryProvider)
        .merge(
          ticket: ticket,
          documentIds: [documentId, ...otherIds],
          folderId: folderId,
          title: title,
        );
    return switch (result) {
      Ok() => const Ok(1),
      Err(:final failure) => Err(failure),
    };
  });

  Future<void> split({
    required String ranges,
    required int pageCount,
    required String base,
    required PartTitle title,
  }) async {
    if (_busy) return;
    final repository = ref.read(combineRepositoryProvider);
    final parsed = await repository.parseRanges(ranges, pageCount);
    switch (parsed) {
      case Err(:final failure):
        state = CombineState(failure: failure);
      case Ok(value: final pageRanges):
        await _run((ticket) async {
          final result = await repository.split(
            ticket: ticket,
            documentId: documentId,
            parts: splitParts(pageRanges, base, title),
          );
          return switch (result) {
            Ok(:final value) => Ok(value.length),
            Err(:final failure) => Err(failure),
          };
        });
    }
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != CombinePhase.running) return;
    state = state.copyWith(cancelling: true);
    await ref.read(combineRepositoryProvider).cancel(ticket);
  }

  bool get _busy => state.phase == CombinePhase.running;

  Future<void> _run(
    Future<Result<int, CombineFailure>> Function(int ticket) work,
  ) async {
    if (_busy) return;
    final repository = ref.read(combineRepositoryProvider);
    final unlock = ref.read(lifetimeUnlockStoreProvider).current;
    await repository.setUnlocked(unlocked: unlock.isUnlocked);
    final ticket = await repository.newTicket();
    state = CombineState(phase: CombinePhase.running, ticket: ticket);
    final watching = repository.watch(ticket).listen((step) {
      if (_busy) state = state.copyWith(done: step.done, total: step.total);
    });
    final result = await work(ticket);
    unawaited(watching.cancel());
    state = switch (result) {
      Ok(:final value) => CombineState(
        phase: CombinePhase.done,
        created: value,
      ),
      Err(failure: CombineCancelled()) => const CombineState(),
      Err(:final failure) => CombineState(failure: failure),
    };
    if (result is Ok) ref.invalidate(folderDocumentsControllerProvider);
  }
}
