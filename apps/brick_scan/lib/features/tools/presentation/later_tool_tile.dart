import 'package:brick_scan/features/tools/domain/scan_tool.dart';
import 'package:brick_scan/features/tools/presentation/tool_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class LaterToolTile extends StatelessWidget {
  const new({required this.tool, super.key});

  final LaterTool tool;

  Future<void> _explain(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickBottomSheet.show<void>(
      context: context,
      title: l10n.laterToolName(tool),
      closeLabel: l10n.toolsLaterClose,
      builder: (context) => Text(
        l10n.toolsLaterMessage,
        style: context.brick.typography.callout.copyWith(
          color: context.brick.colors.muted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final name = l10n.laterToolName(tool);
    return Semantics(
      button: true,
      label: l10n.toolsLaterLabel(name),
      onTap: () => _explain(context),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: tokens.motion.pressOpacity,
            child: BrickRoundButton(
              icon: tool.icon,
              label: name,
              haptic: BrickHapticKind.selection,
              onPressed: () => _explain(context),
            ),
          ),
          BrickBadge(label: l10n.toolsLaterBadge),
          SizedBox(height: tokens.spacing.sm),
        ],
      ),
    );
  }
}
