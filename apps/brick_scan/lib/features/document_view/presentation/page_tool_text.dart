import 'package:brick_scan/features/document_view/domain/page_tool.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

extension PageToolText on AppLocalizations {
  String pageTool(PageTool tool) => switch (tool) {
    PageTool.edit => documentPageEdit,
    PageTool.look => documentPageLook,
    PageTool.corners => documentPageCorners,
    PageTool.rotateLeft => documentPageRotateLeft,
    PageTool.rotateRight => documentPageRotateRight,
    PageTool.allTools => documentPageAllTools,
    PageTool.share => documentPageShare,
    PageTool.text => documentPageText,
    PageTool.sign => documentPageSign,
    PageTool.codes => documentPageCodes,
    PageTool.brightness => documentPageBrightness,
    PageTool.trim => documentPageTrim,
    PageTool.copyImage => documentPageCopyImage,
  };

  String pageBlock(PageToolBlock block) => switch (block) {
    PageToolBlock.pdfPage => editingNotForPdfReason,
    PageToolBlock.cardPage => editingNotForCardReason,
    PageToolBlock.noImageClipboard => documentBlockNoImageClipboard,
  };
}

IconData pageToolIcon(PageTool tool) => switch (tool) {
  PageTool.edit => Icons.tune_rounded,
  PageTool.look => Icons.palette_outlined,
  PageTool.corners => Icons.crop_rounded,
  PageTool.rotateLeft => Icons.rotate_left_rounded,
  PageTool.rotateRight => Icons.rotate_right_rounded,
  PageTool.allTools => Icons.handyman_outlined,
  PageTool.share => Icons.ios_share_rounded,
  PageTool.text => Icons.notes_rounded,
  PageTool.sign => Icons.draw_outlined,
  PageTool.codes => Icons.qr_code_2_rounded,
  PageTool.brightness => Icons.brightness_6_outlined,
  PageTool.trim => Icons.content_cut_rounded,
  PageTool.copyImage => Icons.image_outlined,
};
