import 'package:brick_scan/features/erase/domain/erase_failure.dart';
import 'package:brick_scan/features/erase/domain/erase_stroke.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'erase_state.freezed.dart';

enum EraseTool { paint, unpaint }

@freezed
abstract class EraseState with _$EraseState {
  const factory({
    @Default(false) bool ready,
    SignPage? page,
    SignPage? erased,
    @Default(<EraseStroke>[]) List<EraseStroke> strokes,
    @Default(EraseTool.paint) EraseTool tool,
    @Default(1) int brushIndex,
    int? box,
    @Default(false) bool canUndo,
    @Default(false) bool working,
    @Default(false) bool showBefore,
    @Default(false) bool saved,
    EraseFailure? failure,
  }) = _EraseState;

  const new _();

  double get brush => eraseBrushes[brushIndex];

  SignPage? get shown => showBefore ? page : erased ?? page;

  bool get applied => erased != null;

  EraseStroke? get boxStroke {
    final index = box;
    return index == null || index >= strokes.length ? null : strokes[index];
  }
}
