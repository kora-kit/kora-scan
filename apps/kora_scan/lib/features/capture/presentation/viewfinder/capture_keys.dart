import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class CaptureKeys extends StatelessWidget {
  const new({required this.onShutter, required this.child, super.key});

  static final Set<LogicalKeyboardKey> _shutterKeys = {
    LogicalKeyboardKey.audioVolumeUp,
    LogicalKeyboardKey.audioVolumeDown,
    LogicalKeyboardKey.camera,
  };

  final VoidCallback? onShutter;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (!_shutterKeys.contains(event.logicalKey)) {
          return KeyEventResult.ignored;
        }
        final onShutter = this.onShutter;
        if (onShutter == null || ModalRoute.of(context)?.isCurrent != true) {
          return KeyEventResult.ignored;
        }
        if (event is KeyDownEvent) onShutter();
        return KeyEventResult.handled;
      },
      child: child,
    );
  }
}
