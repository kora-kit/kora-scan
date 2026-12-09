import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'corner_editor_controller.freezed.dart';
part 'corner_editor_controller.g.dart';

const _originalSide = 2048;
const _smallStep = 0.005;
const _largeStep = 0.05;

enum CornerStep { small, large }

@freezed
abstract class CornerEditorState with _$CornerEditorState {
  const factory({
    required ScanPage page,
    required bool back,
    required Uint8List original,
    required PageCorners? detected,
    required PageCorners corners,
    required CornerProblem? problem,
    required PageCorners initial,
    @Default(1) int pageCount,
    @Default(0) int quarterTurns,
    Corner? selected,
    @Default(<PageCorners>[]) List<PageCorners> undo,
    @Default(<PageCorners>[]) List<PageCorners> redo,
  }) = _CornerEditorState;

  const new _();

  bool get changed => corners != initial || quarterTurns % 4 != 0;

  bool get whole => corners == PageCorners.wholeImage(page.width, page.height);

  bool get atDetected => detected == null || corners == detected;
}

@riverpod
class CornerEditorController extends _$CornerEditorController {
  @override
  Future<Result<CornerEditorState, DocumentFailure>> build(
    String documentId,
    String pageId,
    bool back,
  ) async {
    final repository = ref.read(documentRepositoryProvider);
    final detail = await repository.getDocument(documentId);
    final original = back
        ? await repository.renderBackOriginal(pageId, _originalSide)
        : await repository.renderOriginal(pageId, _originalSide);
    final detected = back
        ? await repository.detectBackEdges(pageId)
        : await repository.detectEdges(pageId);
    switch ((detail, original, detected)) {
      case (Ok(value: final detail), Ok(value: final bytes), Ok(:final value)):
        final found = detail.pages.where((p) => p.id == pageId).firstOrNull;
        final page = back ? _asBack(found) : found;
        if (page == null) return const Err(DocumentPageNotFound());
        final start =
            page.corners ??
            value ??
            PageCorners.wholeImage(page.width, page.height);
        return Ok(
          _withCorners(
            CornerEditorState(
              page: page,
              back: back,
              original: bytes,
              detected: value,
              corners: start,
              problem: null,
              initial: start,
              pageCount: detail.pages.length,
            ),
            start,
          ),
        );
      case (Err(:final failure), _, _) ||
          (_, Err(:final failure), _) ||
          (_, _, Err(:final failure)):
        return Err(failure);
    }
  }

  ScanPage? _asBack(ScanPage? page) => switch (page?.card?.back) {
    final side? => page?.copyWith(
      width: side.width,
      height: side.height,
      corners: side.corners,
    ),
    null => null,
  };

  CornerEditorState _withCorners(CornerEditorState state, PageCorners next) {
    final page = state.page;
    return state.copyWith(
      corners: next,
      problem: ref
          .read(documentRepositoryProvider)
          .cornerProblem(page.width, page.height, next),
    );
  }

  void _update(PageCorners Function(CornerEditorState state) change) {
    if (state.value case Ok(:final value)) {
      state = AsyncData(Ok(_withCorners(value, change(value))));
    }
  }

  void _edit(CornerEditorState Function(CornerEditorState state) change) {
    if (state.value case Ok(:final value)) {
      state = AsyncData(Ok(change(value)));
    }
  }

  void beginChange() =>
      _edit((s) => s.copyWith(undo: [...s.undo, s.corners], redo: const []));

  void _step(PageCorners Function(CornerEditorState state) change) {
    beginChange();
    _update(change);
  }

  void undo() => _edit((s) {
    if (s.undo.isEmpty) return s;
    return _withCorners(
      s.copyWith(
        undo: s.undo.sublist(0, s.undo.length - 1),
        redo: [...s.redo, s.corners],
      ),
      s.undo.last,
    );
  });

  void redo() => _edit((s) {
    if (s.redo.isEmpty) return s;
    return _withCorners(
      s.copyWith(
        undo: [...s.undo, s.corners],
        redo: s.redo.sublist(0, s.redo.length - 1),
      ),
      s.redo.last,
    );
  });

  void select(Corner? corner) => _edit((s) => s.copyWith(selected: corner));

  void turn(int quarterTurns) => _edit(
    (s) => s.copyWith(quarterTurns: (s.quarterTurns + quarterTurns) % 4),
  );

  Offset _clamp(ScanPage page, Offset point) => Offset(
    point.dx.clamp(0, page.width - 1.0),
    point.dy.clamp(0, page.height - 1.0),
  );

  void moveCorner(Corner corner, Offset to) =>
      _update((s) => s.corners.moved(corner, _clamp(s.page, to)));

  void moveEdge(Corner from, Offset delta) => _update((s) {
    final to = Corner.values[(from.index + 1) % Corner.values.length];
    return s.corners
        .moved(from, _clamp(s.page, s.corners[from] + delta))
        .moved(to, _clamp(s.page, s.corners[to] + delta));
  });

  void nudge(Corner corner, Offset direction, CornerStep step) => _step((s) {
    final fraction = switch (step) {
      CornerStep.small => _smallStep,
      CornerStep.large => _largeStep,
    };
    final size = math.min(s.page.width, s.page.height) * fraction;
    return s.corners.moved(
      corner,
      _clamp(s.page, s.corners[corner] + direction * math.max(size, 1)),
    );
  });

  void resetToDetected() => _step((s) => s.detected ?? s.corners);

  void useWholeImage() =>
      _step((s) => PageCorners.wholeImage(s.page.width, s.page.height));

  bool dropsTrim() {
    final current = state.value;
    if (current is! Ok<CornerEditorState, DocumentFailure>) return false;
    final editor = current.value;
    final trim = editor.page.trim;
    if (back || trim == null || editor.corners == editor.page.corners) {
      return false;
    }
    return ref
            .read(documentRepositoryProvider)
            .trimProblem(
              width: editor.page.width,
              height: editor.page.height,
              corners: editor.corners,
              trim: trim,
            ) !=
        null;
  }

  Future<DocumentFailure?> confirm() {
    final current = state.value;
    if (current is! Ok<CornerEditorState, DocumentFailure>) {
      return Future.value();
    }
    final editor = current.value;
    final edits = [
      if (dropsTrim())
        TrimEdit(pageId: pageId, before: editor.page.trim, after: null),
      if (editor.corners != editor.page.corners)
        CornersEdit(
          pageId: pageId,
          before: editor.page.corners,
          after: editor.corners,
          back: back,
        ),
      if (editor.quarterTurns % 4 != 0)
        RotateEdit(pageIds: [pageId], quarterTurns: editor.quarterTurns),
    ];
    if (edits.isEmpty) return Future.value();
    return ref
        .read(editHistoryProvider(documentId).notifier)
        .apply(edits.length == 1 ? edits.single : CombinedEdit(edits));
  }
}
