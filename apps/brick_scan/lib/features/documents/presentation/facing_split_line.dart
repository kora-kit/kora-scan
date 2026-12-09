import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const double minSplitAt = 0.05;
const double _smallStep = 0.005;
const double _largeStep = 0.05;

double clampSplit(double value) => value.clamp(minSplitAt, 1 - minSplitAt);

class FacingSplitLine extends StatelessWidget {
  const new({required this.splitAt, required this.onChanged, super.key});

  final double splitAt;
  final ValueChanged<double> onChanged;

  void _nudge(double step) => onChanged(clampSplit(splitAt + step));

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final step = HardwareKeyboard.instance.isShiftPressed
        ? _largeStep
        : _smallStep;
    return switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => _handled(() => _nudge(-step)),
      LogicalKeyboardKey.arrowRight => _handled(() => _nudge(step)),
      _ => KeyEventResult.ignored,
    };
  }

  KeyEventResult _handled(VoidCallback action) {
    action();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final target = tokens.spacing.minTapTarget;
    String percent(double value) =>
        l10n.facingSplitPosition((clampSplit(value) * 100).round());
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final x = splitAt * width;
        return Stack(
          children: [
            Positioned(
              left: x - target / 2,
              top: 0,
              bottom: 0,
              width: target,
              child: Focus(
                onKeyEvent: _onKey,
                child: Semantics(
                  slider: true,
                  label: l10n.facingSplitLine,
                  value: percent(splitAt),
                  increasedValue: percent(splitAt + _largeStep),
                  decreasedValue: percent(splitAt - _largeStep),
                  onIncrease: () => _nudge(_largeStep),
                  onDecrease: () => _nudge(-_largeStep),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragUpdate: (details) => onChanged(
                      clampSplit(splitAt + details.delta.dx / width),
                    ),
                    child: Center(
                      child: ColoredBox(
                        color: tokens.colors.primary,
                        child: SizedBox(
                          width: tokens.spacing.xxs,
                          height: double.infinity,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
