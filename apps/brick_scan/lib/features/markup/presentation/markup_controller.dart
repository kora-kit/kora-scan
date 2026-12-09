import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/markup/data/markup_providers.dart';
import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/domain/markup_failure.dart';
import 'package:brick_scan/features/markup/presentation/markup_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:brick_scan/features/markup/presentation/markup_state.dart';

part 'markup_controller.g.dart';

@riverpod
class MarkupController extends _$MarkupController {
  final List<Future<void> Function()> _undo = [];

  @override
  MarkupState build(String pageId) {
    unawaited(Future.microtask(_load));
    return const MarkupState();
  }

  Future<void> _load() async {
    final repository = ref.read(markupRepositoryProvider);
    final colours = await repository.colours();
    final page = await repository.page(pageId);
    final listed = await repository.list(pageId);
    if (!ref.mounted) return;
    String first(MarkingKind kind) => colours
        .where((colour) => colour.kind == kind)
        .map((colour) => colour.name)
        .firstWhere((_) => true, orElse: () => '');
    state = state.copyWith(
      ready: true,
      colours: colours,
      page: switch (page) {
        Ok(:final value) => value,
        Err() => null,
      },
      markings: switch (listed) {
        Ok(:final value) => value,
        Err() => const [],
      },
      penColour: first(MarkingKind.pen),
      highlightColour: first(MarkingKind.highlight),
      failure: switch ((page, listed)) {
        (Err(:final failure), _) => failure,
        (_, Err(:final failure)) => failure,
        _ => null,
      },
    );
  }

  void useTool(MarkTool tool) =>
      state = state.copyWith(tool: tool, selected: null, failure: null);

  void useColour(String name) => state = state.tool == MarkTool.highlight
      ? state.copyWith(highlightColour: name)
      : state.copyWith(penColour: name);

  void useWidth(int index) => state = state.copyWith(widthIndex: index);

  void select(String? id) => state = state.copyWith(selected: id);

  void setHidden({required bool hidden}) =>
      state = state.copyWith(hidden: hidden, selected: null);

  Marking? nearest(MarkPoint point, {bool notesOnly = false}) {
    const within = markReach;
    Marking? best;
    var bestDistance = within * within;
    for (final marking in state.markings) {
      if (notesOnly && marking.kind != MarkingKind.note) continue;
      final distance = marking.distanceTo(point);
      if (distance <= bestDistance) {
        best = marking;
        bestDistance = distance;
      }
    }
    return best;
  }

  Future<void> draw(List<MarkPoint> points) async {
    if (!state.draws || points.isEmpty) return;
    final kind = state.kind;
    final (colour, width) = (state.colour, state.width);
    await _added(
      () => ref
          .read(markupRepositoryProvider)
          .addStroke(
            pageId: pageId,
            kind: kind,
            colour: colour,
            width: width,
            points: points,
          ),
    );
  }

  Future<bool> addNote(MarkPoint at, String text) {
    final colour = state.penColour;
    return _added(
      () => ref
          .read(markupRepositoryProvider)
          .addNote(pageId: pageId, colour: colour, at: at, text: text),
    );
  }

  Future<bool> editNote(String id, String text) async {
    final before = _find(id)?.note;
    final changed = await _changed(id, note: text);
    if (changed && before != null) {
      _remember(() => _changed(id, note: before));
    }
    return changed;
  }

  Future<void> move(String id, MarkPoint by) async {
    final before = _find(id)?.anchor;
    if (!await _changed(id, moveBy: by) || before == null) return;
    final after = _find(id)?.anchor;
    if (after == null) return;
    _remember(
      () =>
          _changed(id, moveBy: (x: before.x - after.x, y: before.y - after.y)),
    );
  }

  Future<void> remove(String id) async {
    final marking = _find(id);
    if (marking == null) return;
    final result = await ref.read(markupRepositoryProvider).delete(id);
    if (!ref.mounted) return;
    switch (result) {
      case Ok():
        _show(
          state.markings.where((kept) => kept.id != id).toList(),
          selected: null,
        );
        _remember(() => _restore(marking));
      case Err(:final failure):
        state = state.copyWith(failure: failure);
    }
  }

  Future<void> undo() async {
    if (_undo.isEmpty) return;
    final step = _undo.removeLast();
    final kept = [..._undo];
    await step();
    _undo
      ..clear()
      ..addAll(kept);
    if (ref.mounted) state = state.copyWith(canUndo: _undo.isNotEmpty);
  }

  Marking? _find(String id) {
    for (final marking in state.markings) {
      if (marking.id == id) return marking;
    }
    return null;
  }

  void _remember(Future<void> Function() inverse) {
    _undo.add(inverse);
    state = state.copyWith(canUndo: true);
  }

  void _show(List<Marking> markings, {required String? selected}) {
    state = state.copyWith(
      markings: markings,
      selected: selected,
      failure: null,
    );
    ref.invalidate(pagePreviewProvider);
  }

  Future<bool> _added(
    Future<Result<Marking, MarkupFailure>> Function() add,
  ) async {
    final result = await add();
    if (!ref.mounted) return false;
    switch (result) {
      case Ok(:final value):
        _show([...state.markings, value], selected: state.selected);
        _remember(() => _removeQuietly(value.id));
        return true;
      case Err(:final failure):
        state = state.copyWith(failure: failure);
        return false;
    }
  }

  Future<void> _removeQuietly(String id) async {
    final result = await ref.read(markupRepositoryProvider).delete(id);
    if (!ref.mounted || result is Err) return;
    _show(
      state.markings.where((kept) => kept.id != id).toList(),
      selected: state.selected == id ? null : state.selected,
    );
  }

  Future<void> _restore(Marking marking) async {
    final repository = ref.read(markupRepositoryProvider);
    final at = marking.at;
    final result = at != null
        ? await repository.addNote(
            pageId: pageId,
            colour: marking.colour,
            at: at,
            text: marking.note ?? '',
          )
        : await repository.addStroke(
            pageId: pageId,
            kind: marking.kind,
            colour: marking.colour,
            width: marking.width ?? penWidths.first,
            points: marking.points,
          );
    if (!ref.mounted) return;
    if (result case Ok(:final value)) {
      _show([...state.markings, value], selected: state.selected);
    }
  }

  Future<bool> _changed(String id, {MarkPoint? moveBy, String? note}) async {
    final result = await ref
        .read(markupRepositoryProvider)
        .update(id, moveBy: moveBy, note: note);
    if (!ref.mounted) return false;
    switch (result) {
      case Ok(:final value):
        _show([
          for (final marking in state.markings)
            if (marking.id == id) value else marking,
        ], selected: state.selected);
        return true;
      case Err(:final failure):
        state = state.copyWith(failure: failure);
        return false;
    }
  }
}
