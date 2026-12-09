import 'package:brick_scan/features/document_view/domain/document_tool.dart';
import 'package:material_ui/material_ui.dart';

IconData toolIcon(DocumentTool tool) => switch (tool) {
  DocumentTool.share => Icons.ios_share_rounded,
  DocumentTool.sign => Icons.draw_outlined,
  DocumentTool.addPages => Icons.add_a_photo_outlined,
  DocumentTool.text => Icons.notes_rounded,
  DocumentTool.editPages => Icons.tune_rounded,
  DocumentTool.copyText => Icons.content_copy_rounded,
  DocumentTool.find => Icons.search_rounded,
  DocumentTool.merge => Icons.merge_type_rounded,
  DocumentTool.split => Icons.call_split_rounded,
  DocumentTool.redact => Icons.hide_source_outlined,
  DocumentTool.stamps => Icons.approval_outlined,
  DocumentTool.watermark => Icons.branding_watermark_outlined,
  DocumentTool.print => Icons.print_outlined,
  DocumentTool.rename => Icons.drive_file_rename_outline,
  DocumentTool.pin => Icons.push_pin_outlined,
  DocumentTool.unpin => Icons.push_pin_rounded,
  DocumentTool.move => Icons.drive_file_move_outline,
  DocumentTool.delete => Icons.delete_outline_rounded,
  DocumentTool.info => Icons.info_outline_rounded,
  DocumentTool.recognition => Icons.manage_search_rounded,
  DocumentTool.contact => Icons.contact_page_outlined,
  DocumentTool.pageGrid => Icons.grid_view_rounded,
  DocumentTool.largerPages => Icons.zoom_in_rounded,
  DocumentTool.smallerPages => Icons.zoom_out_rounded,
};
