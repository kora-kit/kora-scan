import 'package:brick_scan/features/editing/domain/adjust_preview.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class AdjustSliders extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.onCommit,
    super.key,
  });

  final Adjustment value;
  final ValueChanged<Adjustment>? onChanged;
  final ValueChanged<Adjustment>? onCommit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AdjustRow(
          label: l10n.adjustBrightness,
          resetLabel: l10n.adjustResetBrightness,
          icon: Icons.brightness_6_outlined,
          amount: value.brightness,
          words: (amount) => amount == 0
              ? l10n.adjustUnchanged
              : amount > 0
              ? l10n.adjustLighter(amount)
              : l10n.adjustDarker(-amount),
          onChanged: onChanged == null
              ? null
              : (amount) => onChanged!(adjustmentOf(amount, value.contrast)),
          onCommit: onCommit == null
              ? null
              : (amount) => onCommit!(adjustmentOf(amount, value.contrast)),
        ),
        _AdjustRow(
          label: l10n.adjustContrast,
          resetLabel: l10n.adjustResetContrast,
          icon: Icons.contrast_rounded,
          amount: value.contrast,
          words: (amount) => amount == 0
              ? l10n.adjustUnchanged
              : amount > 0
              ? l10n.adjustMoreContrast(amount)
              : l10n.adjustLessContrast(-amount),
          onChanged: onChanged == null
              ? null
              : (amount) => onChanged!(adjustmentOf(value.brightness, amount)),
          onCommit: onCommit == null
              ? null
              : (amount) => onCommit!(adjustmentOf(value.brightness, amount)),
        ),
      ],
    );
  }
}

class _AdjustRow extends StatelessWidget {
  const new({
    required this.label,
    required this.resetLabel,
    required this.icon,
    required this.amount,
    required this.words,
    required this.onChanged,
    required this.onCommit,
  });

  final String label;
  final String resetLabel;
  final IconData icon;
  final int amount;
  final String Function(int amount) words;
  final ValueChanged<int>? onChanged;
  final ValueChanged<int>? onCommit;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final onCommit = this.onCommit;
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onDoubleTap: onCommit == null || amount == 0
                ? null
                : () => onCommit(0),
            child: BrickSlider(
              label: label,
              semanticLabel: label,
              value: amount.toDouble(),
              min: -adjustmentLimit.toDouble(),
              max: adjustmentLimit.toDouble(),
              divisions: 2 * adjustmentLimit ~/ adjustmentStep,
              leadingIcon: icon,
              semanticValue: (value) => words(steppedAdjustment(value)),
              onChanged: onChanged == null
                  ? null
                  : (value) => onChanged(steppedAdjustment(value)),
              onChangeEnd: onCommit == null
                  ? null
                  : (value) => onCommit(steppedAdjustment(value)),
            ),
          ),
        ),
        BrickIconButton(
          icon: Icons.restart_alt_rounded,
          label: resetLabel,
          onPressed: onCommit == null || amount == 0 ? null : () => onCommit(0),
        ),
      ],
    );
  }
}
