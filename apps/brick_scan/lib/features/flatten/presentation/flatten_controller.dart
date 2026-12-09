import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/flatten/data/flatten_providers.dart';
import 'package:brick_scan/features/flatten/domain/flatten_failure.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'flatten_controller.freezed.dart';
part 'flatten_controller.g.dart';

@freezed
abstract class FlattenState with _$FlattenState {
  const factory({
    @Default(false) bool ready,
    SignPage? before,
    SignPage? after,
    @Default(false) bool showBefore,
    @Default(false) bool working,
    @Default(false) bool saved,
    FlattenFailure? failure,
  }) = _FlattenState;

  const new _();

  SignPage? get shown => showBefore ? before : after ?? before;
}

@riverpod
class FlattenController extends _$FlattenController {
  @override
  FlattenState build(String pageId, {String? documentId}) {
    unawaited(Future.microtask(_load));
    return const FlattenState();
  }

  Future<void> _load() async {
    final repository = ref.read(flattenRepositoryProvider);
    final before = await repository.current(pageId);
    final after = await repository.preview(pageId);
    if (!ref.mounted) return;
    state = state.copyWith(
      ready: true,
      before: switch (before) {
        Ok(:final value) => value,
        Err() => null,
      },
      after: switch (after) {
        Ok(:final value) => value,
        Err() => null,
      },
      failure: switch ((before, after)) {
        (Err(:final failure), _) => failure,
        (_, Err(:final failure)) => failure,
        _ => null,
      },
    );
  }

  void compare({required bool before}) =>
      state = state.copyWith(showBefore: before);

  Future<void> keep() async {
    state = state.copyWith(working: true, failure: null);
    final result = await ref
        .read(flattenRepositoryProvider)
        .setPage(pageId, on: true);
    if (!ref.mounted) return;
    switch (result) {
      case Ok():
        final document = documentId;
        if (document != null) {
          ref
              .read(editHistoryProvider(document).notifier)
              .record(FlattenEdit(pageId: pageId, on: true));
        }
        ref
          ..invalidate(pagePreviewProvider)
          ..invalidate(documentControllerProvider);
        state = state.copyWith(working: false, saved: true);
      case Err(:final failure):
        state = state.copyWith(working: false, failure: failure);
    }
  }
}
