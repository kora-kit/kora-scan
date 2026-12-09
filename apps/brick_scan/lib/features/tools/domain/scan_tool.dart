enum ToolGroup { scan, bringIn, convert, edit, utilities }

enum ToolNeed { nothing, document, severalPages, page, file }

enum ToolSource { documents, photos, files }

const maxRecentTools = 4;

List<ScanTool> rememberTool(List<ScanTool> recent, ScanTool tool) => [
  tool,
  ...recent.where((other) => other != tool),
].take(maxRecentTools).toList();

enum ScanTool {
  scanPages(ToolGroup.scan, ToolNeed.nothing),
  idCard(ToolGroup.scan, ToolNeed.nothing),
  book(ToolGroup.scan, ToolNeed.nothing),
  businessCard(ToolGroup.scan, ToolNeed.nothing),
  whiteboard(ToolGroup.scan, ToolNeed.nothing),
  importPictures(ToolGroup.bringIn, ToolNeed.nothing),
  importPdfs(ToolGroup.bringIn, ToolNeed.nothing),
  textFile(ToolGroup.convert, ToolNeed.document),
  longPicture(ToolGroup.convert, ToolNeed.document),
  pagesToPhotos(ToolGroup.convert, ToolNeed.document),
  textToPdf(ToolGroup.convert, ToolNeed.file),
  markdownToPdf(ToolGroup.convert, ToolNeed.file),
  sign(ToolGroup.edit, ToolNeed.document),
  erase(ToolGroup.edit, ToolNeed.page),
  blackOut(ToolGroup.edit, ToolNeed.document),
  stamps(ToolGroup.edit, ToolNeed.document),
  watermark(ToolGroup.edit, ToolNeed.document),
  merge(ToolGroup.edit, ToolNeed.document),
  takeOutPages(ToolGroup.edit, ToolNeed.severalPages),
  reorderPages(ToolGroup.edit, ToolNeed.severalPages),
  password(ToolGroup.edit, ToolNeed.document),
  makeSmaller(ToolGroup.edit, ToolNeed.document),
  print(ToolGroup.utilities, ToolNeed.document),
  lockApp(ToolGroup.utilities, ToolNeed.nothing);

  new(this.group, this.need);

  final ToolGroup group;
  final ToolNeed need;

  ToolDestination get destination => InAppDestination(this);

  bool get needsDocument => need != ToolNeed.nothing && need != ToolNeed.file;

  bool get needsFile => need == ToolNeed.file;

  bool get takesFiles => switch (this) {
    textFile ||
    longPicture ||
    pagesToPhotos ||
    watermark ||
    password ||
    makeSmaller ||
    merge ||
    takeOutPages ||
    print => true,
    _ => false,
  };

  bool accepts({required int pageCount}) =>
      need != ToolNeed.severalPages || pageCount > 1;
}

typedef ToolSection = ({ToolGroup group, List<ScanTool> tools});

List<ToolSection> arrangeTools(bool Function(ScanTool tool) matches) => [
  for (final group in ToolGroup.values)
    if ([
          for (final tool in ScanTool.values)
            if (tool.group == group && matches(tool)) tool,
        ]
        case final tools when tools.isNotEmpty)
      (group: group, tools: tools),
];

sealed class ToolDestination {
  const new();
}

final class InAppDestination extends ToolDestination {
  const new(this.tool);

  final ScanTool tool;
}

final class OtherAppDestination extends ToolDestination {
  const new(this.link);

  final Uri link;
}

enum LaterTool {
  editPdfText,
  fillForms,
  pdfToSheets,
  wordToPdf,
  openDocumentToPdf,
  rtfToPdf,
  oldWordToPdf,
  officeToPdf,
  comparePdfs,
  repairPdf,
  pageNumbers,
  headersFooters,
  bookmarks,
  unlockPdf;

  ToolDestination? get destination => null;
}
