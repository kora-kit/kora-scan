import 'package:brick_scan/features/document_view/domain/document_tool.dart';
import 'package:brick_scan/features/document_view/presentation/document_view_text.dart';
import 'package:brick_scan/features/document_view/presentation/tool_icons.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class ToolBar extends StatelessWidget {
  const new({required this.shape, required this.onTool, super.key});

  final DocumentShape shape;
  final ValueChanged<DocumentTool> onTool;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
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
        child: BrickGlass(
          tint: BrickGlassTint.chrome,
          thickness: BrickGlassThickness.thick,
          edge: BrickGlassEdge.all,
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
      return BrickRoundButton(
        icon: toolIcon(tool),
        label: label,
        tone: tool == DocumentTool.delete
            ? BrickRoundTone.danger
            : BrickRoundTone.neutral,
        onPressed: () => onTool(tool),
      );
    }
    final reason = l10n.block(block);
    return BrickPressable(
      onTap: () => BrickToast.show(context, message: reason),
      semanticLabel: l10n.documentToolBlocked(label, reason),
      child: ExcludeSemantics(
        child: BrickRoundButton(
          icon: toolIcon(tool),
          label: label,
          onPressed: null,
        ),
      ),
    );
  }
}
