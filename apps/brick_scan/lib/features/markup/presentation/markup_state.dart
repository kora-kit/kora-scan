import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/domain/markup_failure.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'markup_state.freezed.dart';

enum MarkTool { highlight, pen, note, move, remove }

@freezed
abstract class MarkupState with _$MarkupState {
  const factory({
    @Default(false) bool ready,
    SignPage? page,
    @Default(<MarkColour>[]) List<MarkColour> colours,
    @Default(<Marking>[]) List<Marking> markings,
    @Default(MarkTool.highlight) MarkTool tool,
    @Default('') String penColour,
    @Default('') String highlightColour,
    @Default(1) int widthIndex,
    String? selected,
    @Default(false) bool hidden,
    @Default(false) bool canUndo,
    MarkupFailure? failure,
  }) = _MarkupState;

  const new _();

  MarkingKind get kind => switch (tool) {
    MarkTool.highlight => MarkingKind.highlight,
    MarkTool.note => MarkingKind.note,
    _ => MarkingKind.pen,
  };

  bool get draws => tool == MarkTool.highlight || tool == MarkTool.pen;

  String get colour => tool == MarkTool.highlight ? highlightColour : penColour;

  double get width =>
      (tool == MarkTool.highlight ? highlightWidths : penWidths)[widthIndex];

  List<MarkColour> get choices => [
    for (final colour in colours)
      if (colour.kind ==
          (tool == MarkTool.highlight
              ? MarkingKind.highlight
              : MarkingKind.pen))
        colour,
  ];

  Marking? get chosen {
    for (final marking in markings) {
      if (marking.id == selected) return marking;
    }
    return null;
  }
}
