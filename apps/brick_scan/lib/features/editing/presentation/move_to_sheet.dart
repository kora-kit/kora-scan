import 'package:brick_scan/features/editing/domain/page_order.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class MoveToSheet extends StatefulWidget {
  const new({required this.pageCount, super.key});

  final int pageCount;

  static Future<int?> show(BuildContext context, {required int pageCount}) {
    final l10n = AppLocalizations.of(context);
    return BrickBottomSheet.show<int>(
      context: context,
      title: l10n.editingMoveToTitle,
      closeLabel: l10n.editingClose,
      builder: (_) => MoveToSheet(pageCount: pageCount),
    );
  }

  @override
  State<MoveToSheet> createState() => _MoveToSheetState();
}

class _MoveToSheetState extends State<MoveToSheet> {
  final _text = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final position = positionFrom(_text.text, widget.pageCount);
    if (position == null) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(position);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickInput(
          label: l10n.editingMoveToLabel(widget.pageCount),
          controller: _text,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          autofocus: true,
          errorText: _invalid
              ? l10n.editingMoveToInvalid(widget.pageCount)
              : null,
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: spacing.md),
        BrickButton(label: l10n.editingMove, expand: true, onPressed: _submit),
      ],
    );
  }
}
