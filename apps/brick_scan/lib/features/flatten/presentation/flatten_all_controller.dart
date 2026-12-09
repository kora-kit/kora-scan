import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/flatten/data/flatten_providers.dart';
import 'package:brick_scan/features/flatten/domain/flatten_failure.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'flatten_all_controller.freezed.dart';
part 'flatten_all_controller.g.dart';

@freezed
abstract class FlattenAllOutcome with _$FlattenAllOutcome {
  const factory({
    required bool on,
    required int changed,
    required List<int> refusedPages,
    required bool cancelled,
  }) = _FlattenAllOutcome;
}

@freezed
abstract class FlattenAllState with _$FlattenAllState {
  const factory({
    int? ticket,
    @Default(0) int done,
    @Default(0) int total,
    @Default(false) bool cancelling,
    FlattenAllOutcome? outcome,
    FlattenFailure? failure,
  }) = _FlattenAllState;

  const new _();

  bool get running => ticket != null;
}

@riverpod
class FlattenAllController extends _$FlattenAllController {
  @override
  FlattenAllState build(String documentId) => const FlattenAllState();

  Future<void> run({required bool on}) async {
    if (state.running) return;
    final repository = ref.read(flattenRepositoryProvider);
    final ticket = await repository.newTicket();
    if (!ref.mounted) return;
    state = FlattenAllState(ticket: ticket);
    final watching = repository.watch(ticket).listen((step) {
      if (ref.mounted && state.ticket == ticket) {
        state = state.copyWith(done: step.done, total: step.total);
      }
    });
    final result = await repository.setDocument(
      ticket: ticket,
      documentId: documentId,
      on: on,
    );
    unawaited(watching.cancel());
    final detail = await ref
        .read(documentRepositoryProvider)
        .getDocument(documentId);
    if (!ref.mounted) return;
    ref
      ..invalidate(pagePreviewProvider)
      ..invalidate(documentControllerProvider);
    final order = switch (detail) {
      Ok(:final value) => [for (final page in value.pages) page.id],
      Err() => const <String>[],
    };
    state = switch (result) {
      Ok(:final value) => FlattenAllState(
        outcome: FlattenAllOutcome(
          on: on,
          changed: value.flattened.length,
          refusedPages: [
            for (final (index, id) in order.indexed)
              if (value.refused.contains(id)) index + 1,
          ],
          cancelled: value.cancelled,
        ),
      ),
      Err(:final failure) => FlattenAllState(failure: failure),
    };
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.cancelling) return;
    state = state.copyWith(cancelling: true);
    await ref.read(flattenRepositoryProvider).cancel(ticket);
  }
}
