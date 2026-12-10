import 'package:kora_scan/features/document_view/domain/document_tool.dart';
import 'package:kora_scan/features/document_view/presentation/document_view_text.dart';
import 'package:kora_scan/features/document_view/presentation/tool_icons.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class ToolBar extends StatelessWidget {
  const new({required this.shape, required this.onTool, super.key});

  final DocumentShape shape;
  final ValueChanged<DocumentTool> onTool;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).documentToolsLabel,
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.fromLTRB(
          tokens.spacing.page,
          0,
          tokens.spacing.page,
          tokens.spacing.sm,
        ),
        child: KoraGlass(
          tint: KoraGlassTint.chrome,
          thickness: KoraGlassThickness.thick,
          edge: KoraGlassEdge.all,
          borderRadius: tokens.radius.large,
          floating: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spacing.sm,
              vertical: tokens.spacing.xs,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final tool in barTools)
                  ToolButton(
                    tool: tool,
                    block: toolBlock(tool, shape),
                    onTool: onTool,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ToolButton extends StatelessWidget {
  const new({
    required this.tool,
    required this.block,
    required this.onTool,
    super.key,
  });

  final DocumentTool tool;
  final ToolBlock? block;
  final ValueChanged<DocumentTool> onTool;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = l10n.tool(tool);
    final block = this.block;
    if (block == null) {
      return KoraRoundButton(
        icon: toolIcon(tool),
        label: label,
        tone: tool == DocumentTool.delete
            ? KoraRoundTone.danger
            : KoraRoundTone.neutral,
        onPressed: () => onTool(tool),
      );
    }
    final reason = l10n.block(block);
    return KoraPressable(
      onTap: () => KoraToast.show(context, message: reason),
      semanticLabel: l10n.documentToolBlocked(label, reason),
      child: ExcludeSemantics(
        child: KoraRoundButton(
          icon: toolIcon(tool),
          label: label,
          onPressed: null,
        ),
      ),
    );
  }
}
