import 'package:brick_scan/features/document_view/domain/document_tool.dart';
import 'package:brick_scan/features/document_view/presentation/document_view_text.dart';
import 'package:brick_scan/features/document_view/presentation/tool_icons.dart';
import 'package:brick_scan/features/document_view/presentation/tool_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Future<DocumentTool?> showDocumentMenu(
  BuildContext context, {
  required String title,
  required DocumentShape shape,
  bool pinned = false,
}) {
  final l10n = AppLocalizations.of(context);
  ToolGroup<DocumentTool> group(String name, List<DocumentTool> tools) =>
      ToolGroup(
        title: name,
        items: [
          for (final tool in tools)
            ToolItem(
              value: tool,
              label: l10n.tool(tool),
              icon: toolIcon(tool),
              blockedReason: switch (toolBlock(tool, shape)) {
                final block? => l10n.block(block),
                null => null,
              },
              destructive: tool == DocumentTool.delete,
            ),
        ],
      );
  return ToolSheet.show<DocumentTool>(
    context: context,
    title: title,
    groups: [
      group(l10n.documentGroupDocument, [
        DocumentTool.rename,
        if (pinned) DocumentTool.unpin else DocumentTool.pin,
        DocumentTool.info,
        DocumentTool.move,
        DocumentTool.share,
        DocumentTool.largerPages,
        DocumentTool.smallerPages,
      ]),
      group(l10n.documentGroupText, const [
        DocumentTool.text,
        DocumentTool.copyText,
        DocumentTool.find,
        DocumentTool.recognition,
        DocumentTool.contact,
      ]),
      group(l10n.documentGroupPages, const [
        DocumentTool.editPages,
        DocumentTool.pageGrid,
        DocumentTool.addPages,
      ]),
      group(l10n.documentGroupTools, const [
        DocumentTool.merge,
        DocumentTool.split,
        DocumentTool.sign,
        DocumentTool.redact,
        DocumentTool.stamps,
        DocumentTool.watermark,
        DocumentTool.print,
      ]),
      group(l10n.documentGroupRemove, const [DocumentTool.delete]),
    ],
  );
}
