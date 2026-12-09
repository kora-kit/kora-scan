import 'package:brick_scan/features/document_view/presentation/document_view_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class LanguageSheet extends StatefulWidget {
  const new({required this.supported, required this.chosen, super.key});

  final List<String> supported;
  final List<String> chosen;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<String> supported,
    required List<String> chosen,
  }) => BrickBottomSheet.show<List<String>>(
    context: context,
    title: AppLocalizations.of(context).documentLanguagesTitle,
    builder: (_) => LanguageSheet(supported: supported, chosen: chosen),
  );

  @override
  State<LanguageSheet> createState() => _LanguageSheetState();
}

class _LanguageSheetState extends State<LanguageSheet> {
  late final Set<String> _chosen = {
    for (final code in widget.chosen)
      if (widget.supported.contains(code)) code,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickListSection(
          footer: l10n.documentLanguagesNote,
          children: [
            for (final code in widget.supported)
              BrickCheckItem(
                title: l10n.languageName(code),
                value: _chosen.contains(code),
                onChanged: (on) => setState(
                  () => on ? _chosen.add(code) : _chosen.remove(code),
                ),
              ),
          ],
        ),
        SizedBox(height: context.brick.spacing.md),
        BrickButton(
          label: l10n.documentLanguagesUse,
          expand: true,
          onPressed: () => Navigator.of(context).pop([
            for (final code in widget.supported)
              if (_chosen.contains(code)) code,
          ]),
        ),
      ],
    );
  }
}
