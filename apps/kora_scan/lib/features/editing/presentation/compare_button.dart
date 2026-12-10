import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class CompareButton extends StatelessWidget {
  const new({
    required this.label,
    required this.plain,
    required this.onPlain,
    super.key,
  });

  final String label;
  final bool plain;
  final ValueChanged<bool> onPlain;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: plain,
      child: GestureDetector(
        onLongPressStart: (_) => onPlain(true),
        onLongPressEnd: (_) => onPlain(false),
        onLongPressCancel: () => onPlain(false),
        child: KoraRoundButton(
          icon: plain ? Icons.compare_rounded : Icons.compare_outlined,
          label: label,
          showLabel: false,
          tone: plain ? KoraRoundTone.accent : KoraRoundTone.neutral,
          haptic: KoraHapticKind.selection,
          onPressed: () => onPlain(!plain),
        ),
      ),
    );
  }
}
