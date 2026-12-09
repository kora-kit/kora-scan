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

enum PageToolBlock { notInThisVersion, noImageClipboard }

PageToolBlock? pageToolBlock(PageTool tool) => switch (tool) {
  PageTool.brightness || PageTool.trim => PageToolBlock.notInThisVersion,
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
