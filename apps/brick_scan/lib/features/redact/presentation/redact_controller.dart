import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/redact/data/redact_providers.dart';
import 'package:brick_scan/features/redact/domain/redact_box.dart';
import 'package:brick_scan/features/redact/domain/redact_failure.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'redact_controller.freezed.dart';
part 'redact_controller.g.dart';

enum RedactPhase { editing, running, done }

@freezed
abstract class RedactState with _$RedactState {
  const factory({
    @Default(RedactPhase.editing) RedactPhase phase,
    @Default(0) int pageIndex,
    @Default(<RedactBox>[]) List<RedactBox> boxes,
    int? selected,
    @Default(0) int done,
    @Default(0) int total,
    @Default(false) bool cancelling,
    int? ticket,
    RedactFailure? failure,
  }) = _RedactState;
}

@riverpod
class RedactController extends _$RedactController {
  @override
  RedactState build(String documentId) => const RedactState();

  void showPage(int index) =>
      state = state.copyWith(pageIndex: index, selected: null);

  void add(RedactBox box) {
    if (!box.bigEnough) return;
    state = state.copyWith(
      boxes: [...state.boxes, box],
      selected: state.boxes.length,
      failure: null,
    );
  }

  void select(int? index) => state = state.copyWith(selected: index);

  void move(int index, double dx, double dy) =>
      _replace(index, (box) => box.movedBy(dx, dy));

  void resize(int index, double dw, double dh) =>
      _replace(index, (box) => box.resizedBy(dw, dh));

  void remove(int index) => state = state.copyWith(
    boxes: [...state.boxes]..removeAt(index),
    selected: null,
  );

  Future<void> save(String title) async {
    if (state.phase != RedactPhase.editing || state.boxes.isEmpty) return;
    final repository = ref.read(redactRepositoryProvider);
    final ticket = await repository.newTicket();
    state = state.copyWith(
      phase: RedactPhase.running,
      ticket: ticket,
      failure: null,
    );
    final watching = repository.watch(ticket).listen((step) {
      if (state.phase == RedactPhase.running) {
        state = state.copyWith(done: step.done, total: step.total);
      }
    });
    final result = await repository.redact(
      ticket: ticket,
      documentId: documentId,
      boxes: state.boxes,
      title: title,
    );
    unawaited(watching.cancel());
    state = switch (result) {
      Ok() => state.copyWith(phase: RedactPhase.done),
      Err(failure: RedactCancelled()) => _editing(null),
      Err(:final failure) => _editing(failure),
    };
    if (result is Ok) ref.invalidate(folderDocumentsControllerProvider);
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != RedactPhase.running) return;
    state = state.copyWith(cancelling: true);
    await ref.read(redactRepositoryProvider).cancel(ticket);
  }

  Future<bool> deleteSource() async {
    final result = await ref
        .read(documentRepositoryProvider)
        .deleteDocument(documentId);
    ref.invalidate(folderDocumentsControllerProvider);
    return result is Ok;
  }

  RedactState _editing(RedactFailure? failure) => state.copyWith(
    phase: RedactPhase.editing,
    cancelling: false,
    done: 0,
    total: 0,
    failure: failure,
  );

  void _replace(int index, RedactBox Function(RedactBox) change) {
    final boxes = [...state.boxes];
    boxes[index] = change(boxes[index]);
    state = state.copyWith(boxes: boxes, selected: index);
  }
}
