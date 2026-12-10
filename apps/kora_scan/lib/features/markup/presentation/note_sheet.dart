import 'package:kora_scan/features/markup/domain/marking.dart';
import 'package:kora_scan/features/markup/domain/markup_failure.dart';
import 'package:kora_scan/features/markup/presentation/markup_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

typedef NoteAnswer = ({String? text, bool delete});

class NoteSheet extends StatefulWidget {
  const new({required this.initial, super.key});

  final String? initial;

  static Future<NoteAnswer?> show(BuildContext context, {String? initial}) =>
      KoraBottomSheet.show<NoteAnswer>(
        context: context,
        title: AppLocalizations.of(context).markupNoteTitle,
        builder: (_) => NoteSheet(initial: initial),
      );

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  late final _text = TextEditingController(text: widget.initial);
  MarkupFailure? _failure;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final text = _text.text.trim();
    final failure = text.isEmpty
        ? const MarkupNoteEmpty()
        : text.characters.length > maxNoteCharacters
        ? const MarkupNoteTooLong()
        : null;
    if (failure != null) {
      setState(() => _failure = failure);
      return;
    }
    Navigator.of(context).pop((text: text, delete: false));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KoraInput(
          label: l10n.markupNoteText,
          hint: l10n.markupNoteHint,
          controller: _text,
          maxLines: 4,
          errorText: failure == null ? null : l10n.markupFailure(failure),
          onChanged: (_) => setState(() => _failure = null),
        ),
        SizedBox(height: spacing.md),
        KoraButton(label: l10n.markupNoteSave, expand: true, onPressed: _save),
        if (widget.initial != null) ...[
          SizedBox(height: spacing.sm),
          KoraButton(
            label: l10n.markupDelete,
            icon: Icons.delete_outline,
            variant: KoraButtonVariant.danger,
            expand: true,
            onPressed: () =>
                Navigator.of(context).pop((text: null, delete: true)),
          ),
        ],
      ],
    );
  }
}
