import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/data/combine_providers.dart';
import 'package:brick_scan/features/combine/domain/combine_failure.dart';
import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'split_controller.freezed.dart';
part 'split_controller.g.dart';

enum SplitPhase { editing, running, done }

@freezed
abstract class SplitState with _$SplitState {
  const factory({
    @Default(SplitMode.ranges) SplitMode mode,
    @Default('') String rangesText,
    @Default(<PageRange>[]) List<PageRange> typed,
    @Default(false) bool typedInvalid,
    @Default(<int, int>{}) Map<int, int> groups,
    @Default(1) int currentGroup,
    @Default(SplitPhase.editing) SplitPhase phase,
    @Default(0) int done,
    @Default(0) int total,
    @Default(false) bool cancelling,
    @Default(0) int created,
    int? ticket,
    CombineFailure? failure,
  }) = _SplitState;
}

@riverpod
class SplitController extends _$SplitController {
  @override
  SplitState build(String documentId, String picked) {
    if (picked == splitEveryPage) {
      return const SplitState(mode: SplitMode.each);
    }
    final pages = [for (final page in picked.split(',')) ?int.tryParse(page)];
    if (pages.isEmpty) return const SplitState();
    return SplitState(
      mode: SplitMode.pick,
      groups: {for (final page in pages) page: 1},
    );
  }

  bool get changed =>
      state.rangesText.trim().isNotEmpty || state.groups.isNotEmpty;

  void setMode(SplitMode mode) => state = state.copyWith(mode: mode);

  Future<void> setRanges(String text, int pageCount) async {
    state = state.copyWith(rangesText: text);
    if (text.trim().isEmpty) {
      state = state.copyWith(typed: const [], typedInvalid: false);
      return;
    }
    final parsed = await ref
        .read(combineRepositoryProvider)
        .parseRanges(text, pageCount);
    if (state.rangesText != text) return;
    state = switch (parsed) {
      Ok(:final value) => state.copyWith(typed: value, typedInvalid: false),
      Err() => state.copyWith(typed: const [], typedInvalid: true),
    };
  }

  void togglePage(int page) {
    final groups = {...state.groups};
    if (groups[page] == state.currentGroup) {
      groups.remove(page);
    } else {
      groups[page] = state.currentGroup;
    }
    state = state.copyWith(groups: groups);
  }

  void markPage(int page, {required bool select}) {
    final groups = {...state.groups};
    if (select) {
      groups[page] = state.currentGroup;
    } else {
      groups.remove(page);
    }
    state = state.copyWith(groups: groups);
  }

  void newGroup() {
    if (!state.groups.containsValue(state.currentGroup)) return;
    state = state.copyWith(currentGroup: state.currentGroup + 1);
  }

  List<PageRange>? ranges(int pageCount) => switch (state.mode) {
    SplitMode.ranges => state.typedInvalid ? null : state.typed,
    SplitMode.pick => groupRanges(state.groups),
    SplitMode.each => eachPageRanges(pageCount),
  };

  Future<void> split(List<SplitPart> parts) async {
    if (state.phase != SplitPhase.editing || parts.isEmpty) return;
    final repository = ref.read(combineRepositoryProvider);
    final ticket = await repository.newTicket();
    state = state.copyWith(
      phase: SplitPhase.running,
      ticket: ticket,
      failure: null,
      done: 0,
      total: 0,
      cancelling: false,
    );
    final watching = repository.watch(ticket).listen((step) {
      if (state.phase == SplitPhase.running) {
        state = state.copyWith(done: step.done, total: step.total);
      }
    });
    final result = await repository.split(
      ticket: ticket,
      documentId: documentId,
      parts: parts,
    );
    unawaited(watching.cancel());
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        phase: SplitPhase.done,
        created: value.length,
      ),
      Err(failure: CombineCancelled()) => state.copyWith(
        phase: SplitPhase.editing,
      ),
      Err(:final failure) => state.copyWith(
        phase: SplitPhase.editing,
        failure: failure,
      ),
    };
    if (result is Ok) ref.invalidate(folderDocumentsControllerProvider);
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != SplitPhase.running) return;
    state = state.copyWith(cancelling: true);
    await ref.read(combineRepositoryProvider).cancel(ticket);
  }
}
