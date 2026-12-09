enum ToolGroup { scan, bringIn, convert, edit, utilities }

enum ToolNeed { nothing, document, severalPages, page }

enum ScanTool {
  scanPages(ToolGroup.scan, ToolNeed.nothing),
  idCard(ToolGroup.scan, ToolNeed.nothing),
  book(ToolGroup.scan, ToolNeed.nothing),
  businessCard(ToolGroup.scan, ToolNeed.nothing),
  importPictures(ToolGroup.bringIn, ToolNeed.nothing),
  importPdfs(ToolGroup.bringIn, ToolNeed.nothing),
  textFile(ToolGroup.convert, ToolNeed.document),
  longPicture(ToolGroup.convert, ToolNeed.document),
  pagesToPhotos(ToolGroup.convert, ToolNeed.document),
  sign(ToolGroup.edit, ToolNeed.document),
  erase(ToolGroup.edit, ToolNeed.page),
  blackOut(ToolGroup.edit, ToolNeed.document),
  stamps(ToolGroup.edit, ToolNeed.document),
  merge(ToolGroup.edit, ToolNeed.document),
  takeOutPages(ToolGroup.edit, ToolNeed.severalPages),
  reorderPages(ToolGroup.edit, ToolNeed.severalPages),
  print(ToolGroup.utilities, ToolNeed.document),
  lockApp(ToolGroup.utilities, ToolNeed.nothing);

  new(this.group, this.need);

  final ToolGroup group;
  final ToolNeed need;

  bool get needsDocument => need != ToolNeed.nothing;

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
