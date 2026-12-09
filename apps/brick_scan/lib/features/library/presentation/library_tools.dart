import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/combine/presentation/merge_sheet.dart';
import 'package:brick_scan/features/combine/presentation/split_sheet.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_title_sheet.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/library/presentation/delete_documents.dart';
import 'package:brick_scan/features/library/presentation/library_actions.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/move_documents_sheet.dart';
import 'package:brick_scan/features/print/presentation/print_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum LibraryTool {
  open,
  share,
  sign,
  merge,
  split,
  redact,
  stamps,
  watermark,
  print,
  pin,
  rename,
  move,
  select,
  delete,
}

extension LibraryToolRules on LibraryTool {
  bool availableFor(ScanDocument document) => switch (this) {
    LibraryTool.split => document.pageCount > 1,
    _ => true,
  };
}

Future<void> runLibraryTool(
  BuildContext context,
  WidgetRef ref,
  LibraryTool tool,
  ScanDocument document,
) async {
  switch (tool) {
    case LibraryTool.open:
      await context.push(AppRoutes.documentPath(document.id));
    case LibraryTool.share || LibraryTool.watermark:
      await ExportSheet.show(context, document);
    case LibraryTool.sign || LibraryTool.stamps:
      await context.push(AppRoutes.signPath(document.id));
    case LibraryTool.merge:
      await MergeSheet.show(context, document);
    case LibraryTool.split:
      await SplitSheet.show(context, document);
    case LibraryTool.redact:
      await context.push(AppRoutes.redactPath(document.id));
    case LibraryTool.print:
      await PrintSheet.show(context, document);
    case LibraryTool.pin:
      await ref.read(libraryActionsProvider.notifier).pin([
        document,
      ], pinned: document.pinnedAt == null);
    case LibraryTool.rename:
      await DocumentTitleSheet.show(context, document);
    case LibraryTool.move:
      await showMoveDocuments(context, [document]);
    case LibraryTool.select:
      ref.read(librarySelectionProvider.notifier).start(document.id);
    case LibraryTool.delete:
      await confirmDeleteDocuments(context, ref, [document]);
  }
}
