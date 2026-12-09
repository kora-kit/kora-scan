import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/combine/presentation/merge_sheet.dart';
import 'package:brick_scan/features/combine/presentation/split_sheet.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_title_sheet.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/print/presentation/print_sheet.dart';
import 'package:brick_scan/features/text/presentation/contact_sheet.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _DocumentAction {
  export,
  print,
  sign,
  redact,
  contact,
  merge,
  split,
  flatten,
  rename,
  delete,
}

Future<void> showDocumentActions(
  BuildContext context,
  WidgetRef ref,
  ScanDocument document,
) async {
  final l10n = AppLocalizations.of(context);
  final action = await BrickActionSheet.show<_DocumentAction>(
    context: context,
    title: document.title,
    actions: [
      BrickSheetAction(
        value: _DocumentAction.export,
        label: l10n.exportMenu,
        icon: Icons.ios_share,
      ),
      BrickSheetAction(
        value: _DocumentAction.print,
        label: l10n.printMenu,
        icon: Icons.print_outlined,
      ),
      BrickSheetAction(
        value: _DocumentAction.sign,
        label: l10n.signMenu,
        icon: Icons.draw_outlined,
      ),
      BrickSheetAction(
        value: _DocumentAction.redact,
        label: l10n.redactMenu,
        icon: Icons.hide_source_outlined,
      ),
      if (document.pageCount == 1)
        BrickSheetAction(
          value: _DocumentAction.contact,
          label: l10n.contactMenu,
          icon: Icons.contact_page_outlined,
        ),
      BrickSheetAction(
        value: _DocumentAction.merge,
        label: l10n.mergeMenu,
        icon: Icons.merge_type,
      ),
      if (document.pageCount > 1)
        BrickSheetAction(
          value: _DocumentAction.split,
          label: l10n.splitMenu,
          icon: Icons.call_split,
        ),
      BrickSheetAction(
        value: _DocumentAction.flatten,
        label: l10n.flattenAllMenu,
        icon: Icons.waves_outlined,
      ),
      BrickSheetAction(
        value: _DocumentAction.rename,
        label: l10n.vaultRename,
        icon: Icons.drive_file_rename_outline,
      ),
      BrickSheetAction(
        value: _DocumentAction.delete,
        label: l10n.documentDelete,
        icon: Icons.delete_outline,
        destructive: true,
      ),
    ],
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _DocumentAction.export:
      await ExportSheet.show(context, document);
    case _DocumentAction.print:
      await PrintSheet.show(context, document);
    case _DocumentAction.sign:
      await context.push(AppRoutes.signPath(document.id));
    case _DocumentAction.redact:
      await context.push(AppRoutes.redactPath(document.id));
    case _DocumentAction.contact:
      await ContactSheet.show(context, document);
    case _DocumentAction.merge:
      await MergeSheet.show(context, document);
    case _DocumentAction.split:
      await SplitSheet.show(context, document);
    case _DocumentAction.flatten:
      await context.push(AppRoutes.flattenAllPath(document.id));
    case _DocumentAction.rename:
      await DocumentTitleSheet.show(context, document);
    case _DocumentAction.delete:
      await _confirmDelete(context, ref, document);
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  ScanDocument document,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await BrickConfirmSheet.show(
    context: context,
    title: l10n.documentDeleteTitle,
    message: l10n.documentDeleteMessage(document.title, keepDeletedDays),
    confirmLabel: l10n.documentDelete,
    cancelLabel: l10n.documentKeep,
  );
  if (!confirmed || !context.mounted) return;
  final controller = ref.read(documentControllerProvider(document.id).notifier);
  final failure = await controller.delete();
  if (!context.mounted) return;
  if (failure == null) {
    context.pop();
    return;
  }
  ref.read(documentNoticeProvider(document.id).notifier).failure = failure;
}
