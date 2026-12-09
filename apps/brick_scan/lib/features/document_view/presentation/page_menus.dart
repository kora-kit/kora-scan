import 'package:brick_scan/features/document_view/domain/page_tool.dart';
import 'package:brick_scan/features/document_view/presentation/page_tool_text.dart';
import 'package:brick_scan/features/document_view/presentation/tool_sheet.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<PageTool?> showPageMenu(BuildContext context, ScanPage page) {
  final l10n = AppLocalizations.of(context);
  return ToolSheet.show<PageTool>(
    context: context,
    title: l10n.documentPageMenuTitle,
    groups: [
      ToolGroup(
        title: l10n.documentGroupPage,
        items: [
          for (final tool in pageMenuTools)
            ToolItem(
              value: tool,
              label: l10n.pageTool(tool),
              icon: pageToolIcon(tool),
              blockedReason: switch (pageToolBlock(tool, page)) {
                final block? => l10n.pageBlock(block),
                null => null,
              },
            ),
        ],
      ),
    ],
  );
}

Future<int?> showGoToPage(BuildContext context, int count) {
  final l10n = AppLocalizations.of(context);
  return BrickActionSheet.show<int>(
    context: context,
    title: l10n.documentGoToPage,
    actions: [
      for (var index = 0; index < count; index++)
        BrickSheetAction(
          value: index,
          label: l10n.documentPageOf(index + 1, count),
        ),
    ],
  );
}
