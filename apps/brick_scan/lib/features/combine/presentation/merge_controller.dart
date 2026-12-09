import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/data/combine_providers.dart';
import 'package:brick_scan/features/combine/domain/combine_failure.dart';
import 'package:brick_scan/features/combine/domain/merge_plan.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'merge_controller.freezed.dart';
part 'merge_controller.g.dart';

enum MergeStep { choose, order }

enum MergePhase { editing, running, done }

@freezed
abstract class MergeState with _$MergeState {
  const factory({
    @Default(MergeStep.choose) MergeStep step,
    @Default(<String>[]) List<String> chosen,
    @Default(MergePhase.editing) MergePhase phase,
    @Default(false) bool folderPicked,
    String? folderId,
    @Default(0) int done,
    @Default(0) int total,
    @Default(false) bool cancelling,
    int? ticket,
    CombineFailure? failure,
    String? createdId,
  }) = _MergeState;
}

@riverpod
class MergeController extends _$MergeController {
  @override
  MergeState build(String seed) => MergeState(chosen: seedIds(seed));

  bool get changed =>
      !listEquals(seedIds(seed), state.chosen) || state.folderPicked;

  void toggle(String id) {
    final chosen = [...state.chosen];
    if (!chosen.remove(id)) chosen.add(id);
    state = state.copyWith(chosen: chosen, failure: null);
  }

  void next() {
    if (state.chosen.length < 2) return;
    state = state.copyWith(step: MergeStep.order);
  }

  void back() => state = state.copyWith(step: MergeStep.choose);

  void move(String id, int offset) {
    final from = state.chosen.indexOf(id);
    final to = from + offset;
    if (from < 0 || to < 0 || to >= state.chosen.length) return;
    final chosen = [...state.chosen]
      ..removeAt(from)
      ..insert(to, id);
    state = state.copyWith(chosen: chosen);
  }

  void reorder(int from, int target) {
    if (from == target) return;
    final chosen = [...state.chosen];
    final id = chosen.removeAt(from);
    chosen.insert(target, id);
    state = state.copyWith(chosen: chosen);
  }

  int remove(String id) {
    final index = state.chosen.indexOf(id);
    if (index < 0) return index;
    state = state.copyWith(chosen: [...state.chosen]..removeAt(index));
    return index;
  }

  void restore(String id, int index) {
    if (state.chosen.contains(id)) return;
    final at = index.clamp(0, state.chosen.length);
    state = state.copyWith(chosen: [...state.chosen]..insert(at, id));
  }

  void pickFolder(String? folderId) =>
      state = state.copyWith(folderPicked: true, folderId: folderId);

  Future<void> merge({required String title, required String? folderId}) async {
    if (state.phase != MergePhase.editing || state.chosen.length < 2) return;
    final repository = ref.read(combineRepositoryProvider);
    final ticket = await repository.newTicket();
    state = state.copyWith(
      phase: MergePhase.running,
      ticket: ticket,
      failure: null,
      done: 0,
      total: 0,
      cancelling: false,
    );
    final watching = repository.watch(ticket).listen((step) {
      if (state.phase == MergePhase.running) {
        state = state.copyWith(done: step.done, total: step.total);
      }
    });
    final result = await repository.merge(
      ticket: ticket,
      documentIds: state.chosen,
      folderId: folderId,
      title: title,
    );
    unawaited(watching.cancel());
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        phase: MergePhase.done,
        createdId: value.id,
      ),
      Err(failure: CombineCancelled()) => state.copyWith(
        phase: MergePhase.editing,
      ),
      Err(:final failure) => state.copyWith(
        phase: MergePhase.editing,
        failure: failure,
      ),
    };
    if (result is Ok) ref.invalidate(folderDocumentsControllerProvider);
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != MergePhase.running) return;
    state = state.copyWith(cancelling: true);
    await ref.read(combineRepositoryProvider).cancel(ticket);
  }
}
