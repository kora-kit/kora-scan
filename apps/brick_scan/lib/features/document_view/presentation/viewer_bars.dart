import 'package:brick_scan/features/document_view/domain/page_tool.dart';
import 'package:brick_scan/features/document_view/presentation/page_tool_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ViewerTopBar extends StatelessWidget {
  const new({
    required this.counter,
    required this.onCounter,
    required this.onFind,
    required this.onMore,
    super.key,
  });

  final String counter;
  final VoidCallback onCounter;
  final VoidCallback onFind;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: Row(
        children: [
          BrickIconButton(
            icon: Icons.arrow_back_rounded,
            label: l10n.documentBack,
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Center(
              child: BrickChip(
                label: counter,
                icon: Icons.unfold_more_rounded,
                onTap: onCounter,
              ),
            ),
          ),
          BrickIconButton(
            icon: Icons.search_rounded,
            label: l10n.documentFind,
            onPressed: onFind,
          ),
          BrickIconButton(
            icon: Icons.more_horiz_rounded,
            label: l10n.documentMore,
            onPressed: onMore,
          ),
        ],
      ),
    );
  }
}

class ViewerBottomBar extends StatelessWidget {
  const new({
    required this.onTool,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final ValueChanged<PageTool> onTool;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  static const List<PageTool> _tools = [
    PageTool.edit,
    PageTool.look,
    PageTool.corners,
    PageTool.share,
    PageTool.text,
    PageTool.allTools,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return SafeArea(
      top: false,
      child: Row(
        children: [
          BrickIconButton(
            icon: Icons.chevron_left_rounded,
            label: l10n.documentPreviousPage,
            onPressed: onPrevious,
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(vertical: spacing.xs),
              child: Row(
                children: [
                  for (final tool in _tools)
                    BrickRoundButton(
                      icon: pageToolIcon(tool),
                      label: l10n.pageTool(tool),
                      onPressed: () => onTool(tool),
                    ),
                ],
              ),
            ),
          ),
          BrickIconButton(
            icon: Icons.chevron_right_rounded,
            label: l10n.documentNextPage,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
