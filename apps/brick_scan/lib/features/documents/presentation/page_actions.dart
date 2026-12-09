import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _PageAction { corners, look, rotate, earlier, later, delete }

Future<void> showPageActions(
  BuildContext context,
  WidgetRef ref, {
  required String documentId,
  required ScanPage page,
  required int pageCount,
}) async {
  final l10n = AppLocalizations.of(context);
  final number = page.position + 1;
  final action = await BrickActionSheet.show<_PageAction>(
    context: context,
    title: l10n.pageLabel(number),
    actions: [
      if (!page.fromPdf) ...[
        BrickSheetAction(
          value: _PageAction.corners,
          label: l10n.pageAdjustCorners,
          icon: Icons.crop,
        ),
        BrickSheetAction(
          value: _PageAction.look,
          label: l10n.pageLookAction(l10n.pageLook(page.look)),
          icon: Icons.tune,
        ),
      ],
      BrickSheetAction(
        value: _PageAction.rotate,
        label: l10n.pageRotate,
        icon: Icons.rotate_right,
      ),
      if (page.position > 0)
        BrickSheetAction(
          value: _PageAction.earlier,
          label: l10n.pageMoveEarlier,
          icon: Icons.arrow_upward,
        ),
      if (number < pageCount)
        BrickSheetAction(
          value: _PageAction.later,
          label: l10n.pageMoveLater,
          icon: Icons.arrow_downward,
        ),
      BrickSheetAction(
        value: _PageAction.delete,
        label: l10n.pageDelete,
        icon: Icons.delete_outline,
        destructive: true,
      ),
    ],
  );
  if (action == null || !context.mounted) return;
  final controller = ref.read(documentControllerProvider(documentId).notifier);
  switch (action) {
    case _PageAction.corners:
      await context.push(AppRoutes.cornersPath(documentId, page.id));
    case _PageAction.look:
      final look = await _chooseLook(context, page.look);
      if (look != null) await controller.setLook(page.id, look);
    case _PageAction.rotate:
      await controller.rotate(page.id);
    case _PageAction.earlier:
      await controller.movePage(page.id, -1);
    case _PageAction.later:
      await controller.movePage(page.id, 1);
    case _PageAction.delete:
      final confirmed = await BrickConfirmSheet.show(
        context: context,
        title: l10n.pageDeleteTitle,
        message: l10n.pageDeleteMessage(number),
        confirmLabel: l10n.pageDelete,
        cancelLabel: l10n.pageKeep,
      );
      if (confirmed) await controller.deletePage(page.id);
  }
}

Future<PageLook?> _chooseLook(BuildContext context, PageLook current) {
  final l10n = AppLocalizations.of(context);
  return BrickActionSheet.show<PageLook>(
    context: context,
    title: l10n.pageLookTitle,
    actions: [
      for (final look in PageLook.values)
        BrickSheetAction(
          value: look,
          label: l10n.pageLook(look),
          icon: look == current ? Icons.check : null,
        ),
    ],
  );
}
