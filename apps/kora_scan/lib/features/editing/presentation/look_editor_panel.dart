import 'package:kora_scan/features/documents/presentation/document_failure_text.dart';
import 'package:kora_scan/features/editing/presentation/look_adjust_slider.dart';
import 'package:kora_scan/features/editing/presentation/look_editor_controller.dart';
import 'package:kora_scan/features/editing/presentation/look_preset_row.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class LookEditorPanel extends StatelessWidget {
  const new({
    required this.editor,
    required this.controller,
    required this.chrome,
    required this.held,
    required this.dragging,
    required this.locked,
    required this.onHold,
    required this.onRelease,
    super.key,
  });

  final LookEditorState editor;
  final LookEditorController controller;
  final Animation<double> chrome;
  final LookSlider? held;
  final bool dragging;
  final bool locked;
  final ValueChanged<LookSlider> onHold;
  final VoidCallback onRelease;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    final spacing = tokens.spacing;
    final failure = editor.failure;
    final value = editor.adjustment;
    return Stack(
      children: [
        Positioned.fill(
          child: FadeTransition(
            opacity: chrome,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.colors.bar,
                border: Border(top: BorderSide(color: tokens.colors.separator)),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: spacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (failure != null)
                LookChrome(
                  chrome: chrome,
                  hidden: dragging,
                  child: KoraStatusBanner(
                    message: l10n.documentFailure(failure),
                    tone: KoraTone.danger,
                    icon: Icons.error_outline,
                  ),
                ),
              for (final slider in LookSlider.values)
                LookAdjustSlider(
                  slider: slider,
                  amount: slider == LookSlider.brightness
                      ? value.brightness
                      : value.contrast,
                  chrome: chrome,
                  held: held == slider,
                  dragging: dragging,
                  onChanged: locked
                      ? null
                      : slider == LookSlider.brightness
                      ? controller.setBrightness
                      : controller.setContrast,
                  onHold: () => onHold(slider),
                  onRelease: onRelease,
                ),
              LookChrome(
                chrome: chrome,
                hidden: dragging,
                child: LookPresetRow(
                  editor: editor,
                  onChoose: locked ? null : controller.choose,
                ),
              ),
              if (editor.offersEveryPage)
                LookChrome(
                  chrome: chrome,
                  hidden: dragging,
                  child: KoraSwitchItem(
                    title: l10n.adjustLookEveryPage,
                    icon: Icons.done_all_rounded,
                    value: editor.everyPage,
                    onChanged: locked
                        ? null
                        : (on) => controller.useForEveryPage(on: on),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
