import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/editing/domain/page_rules.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum PageTool {
  corners,
  backCorners,
  trim,
  look,
  brightness,
  turnRight,
  turnLeft,
  size,
  split,
  erase,
  flatten,
  markup,
  codes,
  earlier,
  later,
  arrange,
  delete,
}

sealed class ToolState {
  const new();
}

final class ToolReady extends ToolState {
  const new();
}

final class ToolBlocked extends ToolState {
  const new(this.block);

  final ToolBlock block;
}

final class ToolNotYet extends ToolState {
  const new();
}

ToolState toolState(PageTool tool, ScanPage page) {
  final block = switch (tool) {
    PageTool.corners || PageTool.look => scannedOnly(page),
    PageTool.size ||
    PageTool.split ||
    PageTool.erase ||
    PageTool.flatten => plainScanOnly(page),
    _ => null,
  };
  if (block != null) return ToolBlocked(block);
  return switch (tool) {
    PageTool.trim || PageTool.brightness => const ToolNotYet(),
    _ => const ToolReady(),
  };
}

bool toolListed(PageTool tool, ScanPage page, int pageCount) => switch (tool) {
  PageTool.backCorners => page.card?.back != null,
  PageTool.earlier => page.position > 0,
  PageTool.later => page.position + 1 < pageCount,
  PageTool.arrange => pageCount > 1,
  _ => true,
};

extension PageToolText on AppLocalizations {
  String toolName(PageTool tool, ScanPage page) => switch (tool) {
    PageTool.corners =>
      page.card == null ? pageAdjustCorners : pageAdjustFrontCorners,
    PageTool.backCorners => pageAdjustBackCorners,
    PageTool.trim => editingTrim,
    PageTool.look => pageLookAction(pageLook(page.look)),
    PageTool.brightness => editingBrightness,
    PageTool.turnRight => editingTurnRight,
    PageTool.turnLeft => editingTurnLeft,
    PageTool.size => pageSizeAction(pageSize(page.pageSize)),
    PageTool.split => facingSplitAction,
    PageTool.erase => eraseAction,
    PageTool.flatten => page.flattened ? flattenStop : flattenAction,
    PageTool.markup => markupAction,
    PageTool.codes => codesAction,
    PageTool.earlier => pageMoveEarlier,
    PageTool.later => pageMoveLater,
    PageTool.arrange => editingArrangePages,
    PageTool.delete => pageDelete,
  };

  String toolLabel(PageTool tool, ScanPage page) {
    final name = toolName(tool, page);
    return switch (toolState(tool, page)) {
      ToolReady() => name,
      ToolNotYet() => editingUnavailable(name),
      ToolBlocked(block: ToolBlock.pdfPage) => editingNotForPdf(name),
      ToolBlocked(block: ToolBlock.cardPage) => editingNotForCard(name),
    };
  }

  String toolReason(ToolState state) => switch (state) {
    ToolReady() => '',
    ToolNotYet() => editingUnavailableReason,
    ToolBlocked(block: ToolBlock.pdfPage) => editingNotForPdfReason,
    ToolBlocked(block: ToolBlock.cardPage) => editingNotForCardReason,
  };
}

IconData toolIcon(PageTool tool) => switch (tool) {
  PageTool.corners => Icons.crop_rounded,
  PageTool.backCorners => Icons.flip_to_back_rounded,
  PageTool.trim => Icons.crop_free_rounded,
  PageTool.look => Icons.tune_rounded,
  PageTool.brightness => Icons.brightness_6_outlined,
  PageTool.turnRight => Icons.rotate_right_rounded,
  PageTool.turnLeft => Icons.rotate_left_rounded,
  PageTool.size => Icons.aspect_ratio_rounded,
  PageTool.split => Icons.vertical_split_outlined,
  PageTool.erase => Icons.auto_fix_high_outlined,
  PageTool.flatten => Icons.waves_outlined,
  PageTool.markup => Icons.border_color_outlined,
  PageTool.codes => Icons.qr_code_scanner_rounded,
  PageTool.earlier => Icons.arrow_upward_rounded,
  PageTool.later => Icons.arrow_downward_rounded,
  PageTool.arrange => Icons.grid_view_rounded,
  PageTool.delete => Icons.delete_outline_rounded,
};
