import 'package:kora_scan/features/tools/domain/scan_tool.dart';
import 'package:kora_scan/features/tools/presentation/tool_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class LaterToolTile extends StatelessWidget {
  const new({required this.tool, super.key});

  final LaterTool tool;

  Future<void> _explain(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return KoraBottomSheet.show<void>(
      context: context,
      title: l10n.laterToolName(tool),
      closeLabel: l10n.toolsLaterClose,
      builder: (context) => Text(
        l10n.toolsLaterMessage,
        style: context.kora.typography.callout.copyWith(
          color: context.kora.colors.muted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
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
            child: KoraRoundButton(
              icon: tool.icon,
              label: name,
              haptic: KoraHapticKind.selection,
              onPressed: () => _explain(context),
            ),
          ),
          KoraBadge(label: l10n.toolsLaterBadge),
          SizedBox(height: tokens.spacing.sm),
        ],
      ),
    );
  }
}
