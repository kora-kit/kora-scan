import 'dart:async';

import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/presentation/page_edit_runner.dart';
import 'package:brick_scan/features/flatten/data/flatten_providers.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'edit_history.freezed.dart';
part 'edit_history.g.dart';

const historyDepth = 50;

enum EditStep { done, undone, redone }

@freezed
abstract class EditHistoryState with _$EditHistoryState {
  const factory({
    @Default(<PageEdit>[]) List<PageEdit> undo,
    @Default(<PageEdit>[]) List<PageEdit> redo,
    PageEdit? latest,
    EditStep? step,
    @Default(0) int serial,
    DocumentFailure? failure,
  }) = _EditHistoryState;

  const new _();

  bool get canUndo => undo.isNotEmpty;

  bool get canRedo => redo.isNotEmpty;
}

@Riverpod(keepAlive: true)
class EditHistory extends _$EditHistory {
  @override
  EditHistoryState build(String documentId) => const EditHistoryState();

  PageEditRunner get _runner => PageEditRunner(
    documentId: documentId,
    documents: ref.read(documentRepositoryProvider),
    flatten: ref.read(flattenRepositoryProvider),
  );

  Future<DocumentFailure?> apply(PageEdit edit) async {
    final failure = await _runner.run(edit);
    await _refresh();
    if (failure != null) {
      state = state.copyWith(failure: failure);
      return failure;
    }
    record(edit);
    return null;
  }

  Future<DocumentFailure?> applyEach(
    List<PageEdit> parts, {
    required void Function(int done) onProgress,
    required bool Function() cancelled,
  }) async {
    final runner = _runner;
    final finished = <PageEdit>[];
    DocumentFailure? failure;
    for (final part in parts) {
      if (cancelled()) break;
      failure = await runner.run(part);
      if (failure != null) break;
      finished.add(part);
      onProgress(finished.length);
    }
    await _refresh();
    if (finished.isNotEmpty) record(CombinedEdit(finished));
    if (failure != null) state = state.copyWith(failure: failure);
    return failure;
  }

  void record(PageEdit edit) {
    final undo = [...state.undo, edit];
    state = state.copyWith(
      undo: undo.length > historyDepth
          ? undo.sublist(undo.length - historyDepth)
          : undo,
      redo: const [],
      latest: edit,
      step: EditStep.done,
      serial: state.serial + 1,
      failure: null,
    );
  }

  Future<DocumentFailure?> undo() async {
    if (!state.canUndo) return null;
    final edit = state.undo.last;
    final failure = await _runner.run(edit.inverse);
    await _refresh();
    if (failure != null) {
      state = state.copyWith(failure: failure);
      return failure;
    }
    state = state.copyWith(
      undo: state.undo.sublist(0, state.undo.length - 1),
      redo: [...state.redo, edit],
      latest: edit,
      step: EditStep.undone,
      serial: state.serial + 1,
      failure: null,
    );
    return null;
  }

  Future<DocumentFailure?> redo() async {
    if (!state.canRedo) return null;
    final edit = state.redo.last;
    final failure = await _runner.run(edit);
    await _refresh();
    if (failure != null) {
      state = state.copyWith(failure: failure);
      return failure;
    }
    state = state.copyWith(
      undo: [...state.undo, edit],
      redo: state.redo.sublist(0, state.redo.length - 1),
      latest: edit,
      step: EditStep.redone,
      serial: state.serial + 1,
      failure: null,
    );
    return null;
  }

  Future<void> changed() async {
    state = EditHistoryState(serial: state.serial + 1);
    await _refresh();
  }

  void settle() => state = state.copyWith(step: null, failure: null);

  Future<void> _refresh() async {
    ref
      ..invalidate(documentControllerProvider(documentId))
      ..invalidate(folderDocumentsControllerProvider);
    await ref.read(documentControllerProvider(documentId).future);
    unawaited(ref.read(textQueueProvider.notifier).resumePending());
  }
}
