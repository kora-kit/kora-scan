import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_controller.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'capture_corner_editor.freezed.dart';
part 'capture_corner_editor.g.dart';

const _photoSide = 2048;
const _smallStep = 0.005;
const _largeStep = 0.05;

@freezed
abstract class CaptureCornerState with _$CaptureCornerState {
  const factory({
    required CapturedPage page,
    required Uint8List photo,
    required PageCorners corners,
    required PageCorners initial,
    required CornerProblem? problem,
    Corner? selected,
    @Default(false) bool searching,
    @Default(false) bool noEdges,
  }) = _CaptureCornerState;

  const new _();

  bool get changed => corners != initial;

  PageCorners get wholePhoto => PageCorners.wholeImage(page.width, page.height);

  bool get whole => corners == wholePhoto;
}

@riverpod
class CaptureCornerEditor extends _$CaptureCornerEditor {
  @override
  Future<Result<CaptureCornerState, CaptureFailure>> build(
    String fileId,
  ) async {
    final captures = ref.read(captureRepositoryProvider);
    final pending = await captures.pending();
    final photo = await captures.preview(fileId, _photoSide);
    switch ((pending, photo)) {
      case (Ok(value: final pages), Ok(value: final bytes)):
        final page = pages.where((p) => p.fileId == fileId).firstOrNull;
        if (page == null) return const Err(CaptureNotFound());
        final start =
            page.detected ?? PageCorners.wholeImage(page.width, page.height);
        return Ok(
          _placed(
            CaptureCornerState(
              page: page,
              photo: bytes,
              corners: start,
              initial: start,
              problem: null,
            ),
            start,
          ),
        );
      case (Err(:final failure), _) || (_, Err(:final failure)):
        return Err(failure);
    }
  }

  CaptureCornerState _placed(CaptureCornerState editor, PageCorners next) =>
      editor.copyWith(
        corners: next,
        noEdges: false,
        problem: ref
            .read(documentRepositoryProvider)
            .cornerProblem(editor.page.width, editor.page.height, next),
      );

  void _change(CaptureCornerState Function(CaptureCornerState editor) change) {
    if (state.value case Ok(:final value)) {
      state = AsyncData(Ok(change(value)));
    }
  }

  Offset _inside(CapturedPage page, Offset point) => Offset(
    point.dx.clamp(0, page.width - 1.0),
    point.dy.clamp(0, page.height - 1.0),
  );

  void select(Corner? corner) => _change((e) => e.copyWith(selected: corner));

  void moveCorner(Corner corner, Offset to) =>
      _change((e) => _placed(e, e.corners.moved(corner, _inside(e.page, to))));

  void moveEdge(Corner from, Offset delta) => _change((e) {
    final to = Corner.values[(from.index + 1) % Corner.values.length];
    return _placed(
      e,
      e.corners
          .moved(from, _inside(e.page, e.corners[from] + delta))
          .moved(to, _inside(e.page, e.corners[to] + delta)),
    );
  });

  void nudge(Corner corner, Offset direction, CornerStep step) => _change((e) {
    final fraction = switch (step) {
      CornerStep.small => _smallStep,
      CornerStep.large => _largeStep,
    };
    final size = math.max(math.min(e.page.width, e.page.height) * fraction, 1);
    return _placed(
      e,
      e.corners.moved(
        corner,
        _inside(e.page, e.corners[corner] + direction * size.toDouble()),
      ),
    );
  });

  void useWholePhoto() => _change((e) => _placed(e, e.wholePhoto));

  Future<void> findEdgesAgain() async {
    _change((e) => e.copyWith(searching: true, noEdges: false));
    final found = await ref.read(captureRepositoryProvider).detectEdges(fileId);
    if (!ref.mounted) return;
    _change(
      (e) => switch (found) {
        Ok(value: final corners?) => _placed(
          e,
          corners,
        ).copyWith(searching: false),
        _ => e.copyWith(searching: false, noEdges: true),
      },
    );
  }
}
