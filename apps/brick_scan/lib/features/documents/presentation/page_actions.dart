import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/codes/presentation/codes_sheet.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/flatten/data/flatten_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _PageAction {
  corners,
  backCorners,
  look,
  size,
  split,
  erase,
  flatten,
  markup,
  codes,
  rotate,
  earlier,
  later,
  delete,
}

enum _SizeScope { page, everyPage }

final class _SizeChoice {
  const new(this.size);

  final PageSize? size;
}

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
          label: page.card == null
              ? l10n.pageAdjustCorners
              : l10n.pageAdjustFrontCorners,
          icon: Icons.crop,
        ),
        if (page.card?.back != null)
          BrickSheetAction(
            value: _PageAction.backCorners,
            label: l10n.pageAdjustBackCorners,
            icon: Icons.flip_to_back,
          ),
        BrickSheetAction(
          value: _PageAction.look,
          label: l10n.pageLookAction(l10n.pageLook(page.look)),
          icon: Icons.tune,
        ),
        if (page.card == null) ...[
          BrickSheetAction(
            value: _PageAction.size,
            label: l10n.pageSizeAction(l10n.pageSize(page.pageSize)),
            icon: Icons.aspect_ratio,
          ),
          BrickSheetAction(
            value: _PageAction.split,
            label: l10n.facingSplitAction,
            icon: Icons.vertical_split_outlined,
          ),
        ],
      ],
      if (!page.fromPdf && page.card == null)
        BrickSheetAction(
          value: _PageAction.erase,
          label: l10n.eraseAction,
          icon: Icons.auto_fix_high_outlined,
        ),
      if (!page.fromPdf && page.card == null)
        BrickSheetAction(
          value: _PageAction.flatten,
          label: page.flattened ? l10n.flattenStop : l10n.flattenAction,
          icon: Icons.waves_outlined,
        ),
      BrickSheetAction(
        value: _PageAction.markup,
        label: l10n.markupAction,
        icon: Icons.border_color_outlined,
      ),
      BrickSheetAction(
        value: _PageAction.codes,
        label: l10n.codesAction,
        icon: Icons.qr_code_scanner,
      ),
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
    case _PageAction.backCorners:
      await context.push(AppRoutes.backCornersPath(documentId, page.id));
    case _PageAction.look:
      final look = await _chooseLook(context, page.look);
      if (look != null) await controller.setLook(page.id, look);
    case _PageAction.size:
      final choice = await _chooseSize(context, page.pageSize);
      if (choice == null || !context.mounted) return;
      final scope = pageCount > 1
          ? await _chooseScope(context)
          : _SizeScope.page;
      if (scope == null) return;
      await controller.setPageSize(
        page.id,
        choice.size,
        everyPage: scope == _SizeScope.everyPage,
      );
    case _PageAction.split:
      await context.push(AppRoutes.facingSplitPath(documentId, page.id));
    case _PageAction.erase:
      await context.push(AppRoutes.erasePath(documentId, page.id));
    case _PageAction.flatten:
      if (page.flattened) {
        await ref.read(flattenRepositoryProvider).setPage(page.id, on: false);
        if (!context.mounted) return;
        ref
          ..invalidate(pagePreviewProvider)
          ..invalidate(documentControllerProvider(documentId));
      } else {
        await context.push(AppRoutes.flattenPath(documentId, page.id));
      }
    case _PageAction.markup:
      await context.push(AppRoutes.markupPath(documentId, page.id));
    case _PageAction.codes:
      await showPageCodes(context, page.id);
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

Future<_SizeChoice?> _chooseSize(BuildContext context, PageSize? current) {
  final l10n = AppLocalizations.of(context);
  return BrickActionSheet.show<_SizeChoice>(
    context: context,
    title: l10n.pageSizeTitle,
    actions: [
      for (final size in <PageSize?>[null, ...PageSize.values])
        BrickSheetAction(
          value: _SizeChoice(size),
          label: l10n.pageSize(size),
          icon: size == current ? Icons.check : null,
        ),
    ],
  );
}

Future<_SizeScope?> _chooseScope(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return BrickActionSheet.show<_SizeScope>(
    context: context,
    title: l10n.pageSizeScopeTitle,
    actions: [
      BrickSheetAction(value: _SizeScope.page, label: l10n.pageSizeThisPage),
      BrickSheetAction(
        value: _SizeScope.everyPage,
        label: l10n.pageSizeEveryPage,
      ),
    ],
  );
}
