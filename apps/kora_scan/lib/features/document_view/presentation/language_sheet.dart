import 'package:kora_scan/features/document_view/presentation/document_view_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class LanguageSheet extends StatefulWidget {
  const new({required this.supported, required this.chosen, super.key});

  final List<String> supported;
  final List<String> chosen;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<String> supported,
    required List<String> chosen,
  }) => KoraBottomSheet.show<List<String>>(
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
        KoraListSection(
          footer: l10n.documentLanguagesNote,
          children: [
            for (final code in widget.supported)
              KoraCheckItem(
                title: l10n.languageName(code),
                value: _chosen.contains(code),
                onChanged: (on) => setState(
                  () => on ? _chosen.add(code) : _chosen.remove(code),
                ),
              ),
          ],
        ),
        SizedBox(height: context.kora.spacing.md),
        KoraButton(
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
