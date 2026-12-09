import 'dart:typed_data';
import 'dart:ui';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_trim.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/domain/page_rules.dart';
import 'package:brick_scan/features/editing/domain/trim_frame.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'trim_editor_controller.freezed.dart';
part 'trim_editor_controller.g.dart';

const _shownSide = 2048;

@freezed
abstract class TrimEditorState with _$TrimEditorState {
  const factory({
    required ScanPage page,
    required Uint8List image,
    required PageTrim frame,
    required PageTrim initial,
    required TrimProblem? problem,
    @Default(1) int pageCount,
    @Default(TrimShape.free) TrimShape shape,
    TrimPart? selected,
  }) = _TrimEditorState;

  const new _();

  double get aspect => displayAspect(page, 0);

  double? get ratio => shapeRatio(shape, page, aspect);

  bool get changed => frame != initial;

  bool get whole => frame.isWhole;

  PageTrim get straight => frame.turned((4 - page.quarterTurns % 4) % 4);
}

@riverpod
class TrimEditorController extends _$TrimEditorController {
  @override
  Future<Result<TrimEditorState, DocumentFailure>> build(
    String documentId,
    String pageId,
  ) async {
    final repository = ref.read(documentRepositoryProvider);
    final detail = await repository.getDocument(documentId);
    final image = await repository.renderUntrimmed(pageId, _shownSide);
    switch ((detail, image)) {
      case (Ok(value: final detail), Ok(value: final bytes)):
        final page = detail.pages.where((p) => p.id == pageId).firstOrNull;
        if (page == null) return const Err(DocumentPageNotFound());
        if (plainScanOnly(page) != null) {
          return const Err(DocumentPdfPageFixed());
        }
        final start = (page.trim ?? PageTrim.whole).turned(page.quarterTurns);
        return Ok(
          _checked(
            TrimEditorState(
              page: page,
              image: bytes,
              frame: start,
              initial: start,
              problem: null,
              pageCount: detail.pages.length,
            ),
          ),
        );
      case (Err(:final failure), _) || (_, Err(:final failure)):
        return Err(failure);
    }
  }

  TrimEditorState _checked(TrimEditorState state) {
    final page = state.page;
    return state.copyWith(
      problem: state.whole
          ? null
          : ref
                .read(documentRepositoryProvider)
                .trimProblem(
                  width: page.width,
                  height: page.height,
                  corners: page.corners,
                  trim: state.straight,
                ),
    );
  }

  void _edit(TrimEditorState Function(TrimEditorState state) change) {
    if (state.value case Ok(:final value)) {
      state = AsyncData(Ok(_checked(change(value))));
    }
  }

  void select(TrimPart? part) => _edit((s) => s.copyWith(selected: part));

  void drag(TrimPart part, Offset by) => _edit(
    (s) => s.copyWith(
      frame: dragPart(s.frame, part, by, ratio: s.ratio, aspect: s.aspect),
    ),
  );

  void nudge(TrimPart part, Offset direction) =>
      drag(part, direction * trimNudge);

  void shape(TrimShape shape) => _edit((s) {
    final next = s.copyWith(shape: shape);
    final ratio = next.ratio;
    return ratio == null
        ? next
        : next.copyWith(frame: fitShape(s.frame, ratio, s.aspect));
  });

  void keepWholePage() => _edit(
    (s) => s.copyWith(
      frame: PageTrim.whole,
      shape: TrimShape.free,
      selected: null,
    ),
  );

  Future<DocumentFailure?> confirm() async {
    final current = state.value;
    if (current is! Ok<TrimEditorState, DocumentFailure>) return null;
    final editor = current.value;
    if (editor.problem != null) return const DocumentTrimTooSmall();
    final after = editor.whole ? null : editor.straight;
    if (after == editor.page.trim) return null;
    return await ref
        .read(editHistoryProvider(documentId).notifier)
        .apply(
          TrimEdit(pageId: pageId, before: editor.page.trim, after: after),
        );
  }
}
