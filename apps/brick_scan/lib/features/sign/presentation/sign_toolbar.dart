import 'package:brick_scan/features/combine/presentation/page_strip.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/export/presentation/export_pages_sheet.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/presentation/page_switcher.dart';
import 'package:brick_scan/features/sign/presentation/sign_controller.dart';
import 'package:brick_scan/features/sign/presentation/signature_picker_sheet.dart';
import 'package:brick_scan/features/sign/presentation/stamp_text_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SignToolbar extends ConsumerWidget {
  const new({
    required this.documentId,
    required this.pageId,
    required this.page,
    required this.pageIndex,
    required this.pageCount,
    required this.title,
    super.key,
  });

  final String documentId;
  final String pageId;
  final SignPage? page;
  final int pageIndex;
  final int pageCount;
  final String title;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final page = this.page;
    if (page == null) return;
    final picked = await SignaturePickerSheet.show(context);
    final controller = ref.read(signControllerProvider(documentId).notifier);
    switch (picked) {
      case null:
        return;
      case PickedSaved(:final signature):
        controller.add(signature, pageId, page.aspect);
      case PickedDrawn(:final drawn):
        controller.addDrawn(drawn, pageId, page.aspect);
    }
  }

  Future<void> _addText(BuildContext context, WidgetRef ref) async {
    final page = this.page;
    if (page == null) return;
    final stamp = await StampTextSheet.show(context);
    if (stamp == null) return;
    ref
        .read(signControllerProvider(documentId).notifier)
        .addText(stamp, pageId, page.aspect);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = signControllerProvider(documentId);
    final sign = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final selected = sign.selected;
    final spacing = context.brick.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pageCount > 1)
          PageSwitcher(
            pageIndex: pageIndex,
            pageCount: pageCount,
            onShow: controller.showPage,
          ),
        SizedBox(height: spacing.sm),
        if (selected == null)
          Row(
            children: [
              Expanded(
                child: BrickButton(
                  label: l10n.signAdd,
                  icon: Icons.draw_outlined,
                  variant: BrickButtonVariant.secondary,
                  expand: true,
                  onPressed: page == null ? null : () => _add(context, ref),
                ),
              ),
              SizedBox(width: spacing.sm),
              Expanded(
                child: BrickButton(
                  label: l10n.stampAdd,
                  icon: Icons.text_fields,
                  variant: BrickButtonVariant.secondary,
                  expand: true,
                  onPressed: page == null ? null : () => _addText(context, ref),
                ),
              ),
            ],
          )
        else
          _SelectedRow(
            documentId: documentId,
            selected: selected,
            pageAspect: page?.aspect,
            pageCount: pageCount,
          ),
        SizedBox(height: spacing.sm),
        Row(
          children: [
            BrickIconButton(
              icon: Icons.undo_rounded,
              label: l10n.exportUndo,
              onPressed: sign.history.isEmpty ? null : controller.undo,
            ),
            SizedBox(width: spacing.sm),
            Expanded(
              child: BrickButton(
                label: l10n.signSave,
                expand: true,
                onPressed: sign.placements.isEmpty
                    ? null
                    : () => controller.save(title),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SelectedRow extends ConsumerWidget {
  const new({
    required this.documentId,
    required this.selected,
    required this.pageAspect,
    required this.pageCount,
  });

  final String documentId;
  final int selected;
  final double? pageAspect;
  final int pageCount;

  Future<void> _copy(
    BuildContext context,
    WidgetRef ref,
    List<ScanPage> pages,
  ) async {
    final controller = ref.read(signControllerProvider(documentId).notifier);
    final aspect = pageAspect;
    final current = ref
        .read(signControllerProvider(documentId))
        .placements[selected]
        .pageId;
    final others = [
      for (final page in pages)
        if (page.id != current) page,
    ];
    if (aspect == null || others.isEmpty) return;
    final chosen = await ExportPagesSheet.show(
      context,
      pages: others,
      chosen: null,
    );
    if (chosen != null) controller.copyTo(selected, chosen, aspect);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(signControllerProvider(documentId).notifier);
    final pages = watchPages(ref, documentId);
    return Row(
      children: [
        Expanded(
          child: BrickButton(
            label: l10n.signRemove,
            icon: Icons.delete_outline,
            variant: BrickButtonVariant.secondary,
            expand: true,
            onPressed: () => controller.remove(selected),
          ),
        ),
        if (pageCount > 1) ...[
          SizedBox(width: context.brick.spacing.sm),
          Expanded(
            child: BrickButton(
              label: l10n.exportCopyToPages,
              icon: Icons.copy_all_rounded,
              variant: BrickButtonVariant.secondary,
              expand: true,
              onPressed: () => _copy(context, ref, pages),
            ),
          ),
        ],
      ],
    );
  }
}
