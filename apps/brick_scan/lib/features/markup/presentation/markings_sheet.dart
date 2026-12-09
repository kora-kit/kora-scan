import 'package:brick_scan/features/markup/domain/marking.dart';
import 'package:brick_scan/features/markup/presentation/markup_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

sealed class MarkingsChoice {
  const new();
}

final class MarkingChosen extends MarkingsChoice {
  const new(this.id);

  final String id;
}

final class NoteAtCentre extends MarkingsChoice {
  const new();
}

const Map<MarkingKind, IconData> _kindIcons = {
  MarkingKind.pen: Icons.edit_outlined,
  MarkingKind.highlight: Icons.border_color_outlined,
  MarkingKind.note: Icons.sticky_note_2_outlined,
};

class MarkingsSheet extends StatelessWidget {
  const new({required this.markings, super.key});

  final List<Marking> markings;

  static Future<MarkingsChoice?> show(
    BuildContext context,
    List<Marking> markings,
  ) => BrickBottomSheet.show<MarkingsChoice>(
    context: context,
    title: AppLocalizations.of(context).markupList,
    builder: (_) => MarkingsSheet(markings: markings),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (markings.isEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: spacing.md),
            child: Text(l10n.markupListEmpty),
          ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final marking in markings)
                BrickListItem(
                  icon: _kindIcons[marking.kind],
                  title: l10n.markLabel(marking),
                  onTap: () =>
                      Navigator.of(context).pop(MarkingChosen(marking.id)),
                ),
            ],
          ),
        ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.markupNoteAtCentre,
          icon: Icons.add_comment_outlined,
          variant: BrickButtonVariant.secondary,
          expand: true,
          onPressed: () => Navigator.of(context).pop(const NoteAtCentre()),
        ),
      ],
    );
  }
}
