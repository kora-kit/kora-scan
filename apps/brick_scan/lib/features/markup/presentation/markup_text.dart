import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/domain/markup_failure.dart';
import 'package:brick_scan/features/markup/presentation/markup_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

const _noteWords = 6;

extension MarkupText on AppLocalizations {
  String markupFailure(MarkupFailure failure) => switch (failure) {
    MarkupPageMissing() => markupPageMissing,
    MarkupPageUnreadable() => markupPageUnreadable,
    MarkupGone() => markupGone,
    MarkupTooMany() => markupTooMany(maxMarkings),
    MarkupNoteTooLong() => markupNoteTooLong(maxNoteCharacters),
    MarkupNoteEmpty() => markupNoteEmpty,
    MarkupInvalid() => markupInvalid,
    MarkupUnexpected(:final code) => markupUnexpected(code),
  };

  String markTool(MarkTool tool) => switch (tool) {
    MarkTool.highlight => markupHighlighter,
    MarkTool.pen => markupPen,
    MarkTool.note => markupNote,
    MarkTool.move => markupMove,
    MarkTool.remove => markupRemove,
  };

  String markColour(String name) => switch (name) {
    'ink' => markupColourInk,
    'red' => markupColourRed,
    'blue' => markupColourBlue,
    'green' => markupColourGreen,
    'yellow' => markupColourYellow,
    'pink' => markupColourPink,
    _ => name,
  };

  String markWidth(int index) => switch (index) {
    0 => markupWidthThin,
    1 => markupWidthMedium,
    _ => markupWidthThick,
  };

  String markLabel(Marking marking) {
    final colour = markColour(marking.colour);
    final note = marking.note;
    return switch (marking.kind) {
      MarkingKind.pen => markupPenLabel(colour),
      MarkingKind.highlight => markupHighlightLabel(colour),
      MarkingKind.note => markupNoteLabel(
        colour,
        (note ?? '').split(RegExp(r'\s+')).take(_noteWords).join(' '),
      ),
    };
  }
}
