import 'package:brick_scan/features/tools/domain/scan_tool.dart';
import 'package:brick_scan/features/tools/presentation/tool_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class ToolStartSheet extends StatelessWidget {
  const new({required this.tool, super.key});

  final ScanTool tool;

  static Future<ToolSource?> show(BuildContext context, ScanTool tool) {
    final l10n = AppLocalizations.of(context);
    return BrickBottomSheet.show<ToolSource>(
      context: context,
      title: l10n.toolName(tool),
      closeLabel: l10n.libraryCancel,
      builder: (_) => ToolStartSheet(tool: tool),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final about = l10n.toolAbout(tool);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            BrickIconTile(icon: tool.icon, soft: true),
            SizedBox(width: tokens.spacing.md),
            if (about != null)
              Expanded(
                child: Text(
                  about,
                  style: tokens.typography.callout.copyWith(
                    color: tokens.colors.muted,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: tokens.spacing.md),
        if (tool.needsFile)
          BrickListItem(
            title: l10n.toolsChooseFile,
            icon: Icons.upload_file_outlined,
            onTap: () => Navigator.of(context).pop(ToolSource.files),
          ),
        if (tool.needsDocument)
          BrickListItem(
            title: l10n.toolsFromDocuments,
            icon: Icons.folder_copy_outlined,
            onTap: () => Navigator.of(context).pop(ToolSource.documents),
          ),
        if (tool.needsDocument)
          BrickListItem(
            title: l10n.toolsFromPhotos,
            icon: Icons.photo_library_outlined,
            onTap: () => Navigator.of(context).pop(ToolSource.photos),
          ),
        if (tool.takesFiles)
          BrickListItem(
            title: l10n.toolsFromFiles,
            icon: Icons.picture_as_pdf_outlined,
            onTap: () => Navigator.of(context).pop(ToolSource.files),
          ),
      ],
    );
  }
}
