import 'package:brick_scan/features/editing/domain/adjust_preview.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

enum LookSlider { brightness, contrast }

class LookChrome extends StatelessWidget {
  const new({
    required this.chrome,
    required this.hidden,
    required this.child,
    this.pinned = false,
    super.key,
  });

  final Animation<double> chrome;
  final bool hidden;
  final bool pinned;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: hidden && !pinned,
    child: FadeTransition(
      opacity: pinned ? kAlwaysCompleteAnimation : chrome,
      child: child,
    ),
  );
}

class LookAdjustSlider extends StatelessWidget {
  const new({
    required this.slider,
    required this.amount,
    required this.chrome,
    required this.held,
    required this.dragging,
    required this.onChanged,
    required this.onHold,
    required this.onRelease,
    super.key,
  });

  final LookSlider slider;
  final int amount;
  final Animation<double> chrome;
  final bool held;
  final bool dragging;
  final ValueChanged<int>? onChanged;
  final VoidCallback onHold;
  final VoidCallback onRelease;

  String _words(AppLocalizations l10n, int amount) => switch (slider) {
    _ when amount == 0 => l10n.adjustUnchanged,
    LookSlider.brightness when amount > 0 => l10n.adjustLighter(amount),
    LookSlider.brightness => l10n.adjustDarker(-amount),
    LookSlider.contrast when amount > 0 => l10n.adjustMoreContrast(amount),
    LookSlider.contrast => l10n.adjustLessContrast(-amount),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final onChanged = this.onChanged;
    final bright = slider == LookSlider.brightness;
    final label = bright ? l10n.adjustBrightness : l10n.adjustContrast;
    final reset = onChanged == null || amount == 0 ? null : () => onChanged(0);
    final row = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.md,
        vertical: spacing.xxs,
      ),
      child: Row(
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: tokens.colors.bar,
                shape: tokens.radius.shape(tokens.radius.card),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.sm,
                  vertical: spacing.xs,
                ),
                child: GestureDetector(
                  onDoubleTap: reset,
                  child: BrickSlider(
                    label: label,
                    semanticLabel: label,
                    value: amount.toDouble(),
                    min: -adjustmentLimit.toDouble(),
                    max: adjustmentLimit.toDouble(),
                    divisions: 2 * adjustmentLimit ~/ adjustmentStep,
                    leadingIcon: bright
                        ? Icons.brightness_6_outlined
                        : Icons.contrast_rounded,
                    semanticValue: (value) =>
                        _words(l10n, steppedAdjustment(value)),
                    onChanged: onChanged == null
                        ? null
                        : (value) {
                            onHold();
                            onChanged(steppedAdjustment(value));
                          },
                    onChangeEnd: (_) => onRelease(),
                  ),
                ),
              ),
            ),
          ),
          LookChrome(
            chrome: chrome,
            hidden: dragging,
            child: BrickIconButton(
              icon: Icons.restart_alt_rounded,
              label: bright
                  ? l10n.adjustResetBrightness
                  : l10n.adjustResetContrast,
              onPressed: reset,
            ),
          ),
        ],
      ),
    );
    return LookChrome(
      chrome: chrome,
      hidden: dragging,
      pinned: held,
      child: row,
    );
  }
}
