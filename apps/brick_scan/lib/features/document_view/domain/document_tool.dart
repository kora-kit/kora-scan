import 'package:brick_scan/features/document_view/domain/page_columns.dart';

enum DocumentTool {
  share,
  sign,
  addPages,
  text,
  editPages,
  copyText,
  find,
  merge,
  split,
  redact,
  stamps,
  watermark,
  print,
  rename,
  pin,
  unpin,
  move,
  delete,
  info,
  recognition,
  contact,
  pageGrid,
  largerPages,
  smallerPages,
}

const List<DocumentTool> barTools = [
  DocumentTool.share,
  DocumentTool.sign,
  DocumentTool.addPages,
  DocumentTool.text,
  DocumentTool.editPages,
  DocumentTool.copyText,
  DocumentTool.find,
  DocumentTool.merge,
  DocumentTool.split,
  DocumentTool.redact,
  DocumentTool.stamps,
  DocumentTool.watermark,
  DocumentTool.print,
  DocumentTool.rename,
  DocumentTool.move,
  DocumentTool.delete,
];

enum ToolBlock {
  onePage,
  pageLimit,
  notOnePage,
  noTextYet,
  largest,
  smallest,
  notBuiltYet,
}

typedef DocumentShape = ({
  int pageCount,
  int columns,
  bool anyText,
  Set<DocumentTool> pending,
});

const maxDocumentPages = 200;

ToolBlock? toolBlock(DocumentTool tool, DocumentShape shape) {
  if (shape.pending.contains(tool)) return ToolBlock.notBuiltYet;
  return switch (tool) {
    DocumentTool.split ||
    DocumentTool.pageGrid ||
    DocumentTool.largerPages ||
    DocumentTool.smallerPages when shape.pageCount < 2 => ToolBlock.onePage,
    DocumentTool.addPages when shape.pageCount >= maxDocumentPages =>
      ToolBlock.pageLimit,
    DocumentTool.contact when shape.pageCount != 1 => ToolBlock.notOnePage,
    DocumentTool.copyText when !shape.anyText => ToolBlock.noTextYet,
    DocumentTool.largerPages when shape.columns <= minPageColumns =>
      ToolBlock.largest,
    DocumentTool.smallerPages when shape.columns >= maxPageColumns =>
      ToolBlock.smallest,
    _ => null,
  };
}
