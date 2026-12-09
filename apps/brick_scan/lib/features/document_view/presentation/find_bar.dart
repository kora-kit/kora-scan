import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class FindBar extends StatelessWidget {
  const new({
    required this.controller,
    required this.found,
    required this.focused,
    required this.searching,
    required this.onChanged,
    required this.onStep,
    required this.onClose,
    super.key,
  });

  final TextEditingController controller;
  final int found;
  final int focused;
  final bool searching;
  final ValueChanged<String> onChanged;
  final ValueChanged<int> onStep;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final query = controller.text.trim();
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: BrickInput(
                label: l10n.documentFindLabel,
                hint: l10n.documentFindHint,
                controller: controller,
                autofocus: true,
                clearLabel: l10n.documentTitleClear,
                textInputAction: TextInputAction.search,
                onChanged: onChanged,
                onSubmitted: (_) => onStep(1),
                errorText: query.isNotEmpty && !searching && found == 0
                    ? l10n.documentFindNone
                    : null,
              ),
            ),
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: EdgeInsets.all(tokens.spacing.sm),
                child: Text(
                  found == 0 ? '' : l10n.documentFindCount(focused + 1, found),
                  style: tokens.typography.label,
                ),
              ),
            ),
            BrickIconButton(
              icon: Icons.keyboard_arrow_up_rounded,
              label: l10n.documentFindPrevious,
              onPressed: found == 0 ? null : () => onStep(-1),
            ),
            BrickIconButton(
              icon: Icons.keyboard_arrow_down_rounded,
              label: l10n.documentFindNext,
              onPressed: found == 0 ? null : () => onStep(1),
            ),
            BrickIconButton(
              icon: Icons.close_rounded,
              label: l10n.documentFindClose,
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}
