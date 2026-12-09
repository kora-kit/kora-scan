import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/page_rules.dart';

enum PageTool {
  edit,
  look,
  corners,
  rotateLeft,
  rotateRight,
  allTools,
  share,
  text,
  sign,
  codes,
  brightness,
  trim,
  copyImage,
}

enum PageToolBlock { pdfPage, cardPage, noImageClipboard }

PageToolBlock? pageToolBlock(PageTool tool, ScanPage page) => switch (tool) {
  PageTool.brightness when page.fromPdf => PageToolBlock.pdfPage,
  PageTool.trim => switch (plainScanOnly(page)) {
    ToolBlock.pdfPage => PageToolBlock.pdfPage,
    ToolBlock.cardPage => PageToolBlock.cardPage,
    null => null,
  },
  PageTool.copyImage => PageToolBlock.noImageClipboard,
  _ => null,
};

const List<PageTool> pageMenuTools = [
  PageTool.rotateLeft,
  PageTool.rotateRight,
  PageTool.sign,
  PageTool.codes,
  PageTool.text,
  PageTool.allTools,
  PageTool.brightness,
  PageTool.trim,
  PageTool.copyImage,
];
