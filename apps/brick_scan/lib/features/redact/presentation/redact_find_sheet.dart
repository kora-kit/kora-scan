import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class RedactFindSheet extends StatefulWidget {
  const new({super.key});

  static Future<String?> show(BuildContext context) =>
      BrickBottomSheet.show<String>(
        context: context,
        title: AppLocalizations.of(context).exportFindWords,
        builder: (_) => const RedactFindSheet(),
      );

  @override
  State<RedactFindSheet> createState() => _RedactFindSheetState();
}

class _RedactFindSheetState extends State<RedactFindSheet> {
  String _query = '';

  void _find() {
    if (_query.trim().isNotEmpty) Navigator.of(context).pop(_query.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.exportFindNote, style: context.brick.typography.footnote),
        SizedBox(height: spacing.md),
        BrickInput(
          label: l10n.exportFindLabel,
          textInputAction: TextInputAction.search,
          onChanged: (text) => setState(() => _query = text),
          onSubmitted: (_) => _find(),
        ),
        SizedBox(height: spacing.lg),
        BrickButton(
          label: l10n.exportFindAction,
          icon: Icons.search_rounded,
          expand: true,
          onPressed: _query.trim().isEmpty ? null : _find,
        ),
      ],
    );
  }
}
