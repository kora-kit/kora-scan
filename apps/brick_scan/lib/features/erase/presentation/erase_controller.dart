import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/erase/data/erase_providers.dart';
import 'package:brick_scan/features/erase/domain/erase_stroke.dart';
import 'package:brick_scan/features/erase/presentation/erase_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:brick_scan/features/erase/presentation/erase_state.dart';

part 'erase_controller.g.dart';

@riverpod
class EraseController extends _$EraseController {
  final List<List<EraseStroke>> _history = [];

  @override
  EraseState build(String pageId) {
    unawaited(Future.microtask(_load));
    return const EraseState();
  }

  Future<void> _load() async {
    final repository = ref.read(eraseRepositoryProvider);
    final page = await repository.preview(pageId, const []);
    final stored = await repository.strokes(pageId);
    if (!ref.mounted) return;
    state = state.copyWith(
      ready: true,
      page: switch (page) {
        Ok(:final value) => value,
        Err() => null,
      },
      strokes: switch (stored) {
        Ok(:final value) => value,
        Err() => const [],
      },
      failure: switch ((page, stored)) {
        (Err(:final failure), _) => failure,
        (_, Err(:final failure)) => failure,
        _ => null,
      },
    );
  }

  void _change(List<EraseStroke> strokes, {int? box}) {
    _history.add(state.strokes);
    state = state.copyWith(
      strokes: strokes,
      box: box,
      canUndo: true,
      erased: null,
      showBefore: false,
      failure: null,
    );
  }

  void useTool(EraseTool tool) => state = state.copyWith(tool: tool, box: null);

  void useBrush(int index) => state = state.copyWith(brushIndex: index);

  void stroke(List<ErasePoint> path) {
    final page = state.page;
    if (path.isEmpty || page == null || state.applied) return;
    switch (state.tool) {
      case EraseTool.paint:
        _change([
          ...state.strokes,
          EraseStroke(width: state.brush, points: path),
        ]);
      case EraseTool.unpaint:
        final kept = unpainted(
          state.strokes,
          path,
          state.brush,
          page.width / page.height,
        );
        if (kept.length != state.strokes.length ||
            kept.indexed.any(
              (entry) =>
                  entry.$2.points.length !=
                  state.strokes[entry.$1].points.length,
            )) {
          _change(kept);
        }
    }
  }

  void addBox() =>
      _change([...state.strokes, EraseStroke.box()], box: state.strokes.length);

  void _reshape(EraseStroke Function(EraseStroke box) change) {
    final (index, box) = (state.box, state.boxStroke);
    if (index == null || box == null) return;
    _change([
      for (final (at, stroke) in state.strokes.indexed)
        if (at == index) change(box) else stroke,
    ], box: index);
  }

  void nudge(double dx, double dy) =>
      _reshape((box) => box.movedBy(dx * eraseNudge, dy * eraseNudge));

  void grow({double length = 0, double thickness = 0}) => _reshape(
    (box) => box.grownBy(
      length: length * eraseNudge * 2,
      thickness: thickness * eraseNudge,
    ),
  );

  void undo() {
    if (_history.isEmpty) return;
    state = state.copyWith(
      strokes: _history.removeLast(),
      canUndo: _history.isNotEmpty,
      box: null,
      erased: null,
      showBefore: false,
      failure: null,
    );
  }

  void clear() {
    if (state.strokes.isNotEmpty) _change(const []);
  }

  void repaint() => state = state.copyWith(erased: null, showBefore: false);

  void compare({required bool before}) =>
      state = state.copyWith(showBefore: before);

  Future<void> apply() async {
    state = state.copyWith(working: true, failure: null);
    final result = await ref
        .read(eraseRepositoryProvider)
        .preview(pageId, state.strokes);
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(working: false, erased: value),
      Err(:final failure) => state.copyWith(working: false, failure: failure),
    };
  }

  Future<void> keep() async {
    state = state.copyWith(working: true, failure: null);
    final result = await ref
        .read(eraseRepositoryProvider)
        .save(pageId, state.strokes);
    if (!ref.mounted) return;
    switch (result) {
      case Ok():
        ref
          ..invalidate(pagePreviewProvider)
          ..invalidate(documentControllerProvider);
        state = state.copyWith(working: false, saved: true);
      case Err(:final failure):
        state = state.copyWith(working: false, failure: failure);
    }
  }
}
