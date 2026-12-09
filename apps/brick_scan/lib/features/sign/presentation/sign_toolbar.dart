import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/presentation/sign_controller.dart';
import 'package:brick_scan/features/sign/presentation/signature_picker_sheet.dart';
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
          Row(
            children: [
              BrickButton(
                label: l10n.signPreviousPage,
                icon: Icons.chevron_left,
                variant: BrickButtonVariant.quiet,
                onPressed: pageIndex > 0
                    ? () => controller.showPage(pageIndex - 1)
                    : null,
              ),
              Expanded(
                child: Text(
                  l10n.signPageOf(pageIndex + 1, pageCount),
                  textAlign: TextAlign.center,
                  style: context.brick.typography.label,
                ),
              ),
              BrickButton(
                label: l10n.signNextPage,
                icon: Icons.chevron_right,
                variant: BrickButtonVariant.quiet,
                onPressed: pageIndex < pageCount - 1
                    ? () => controller.showPage(pageIndex + 1)
                    : null,
              ),
            ],
          ),
        SizedBox(height: spacing.sm),
        Row(
          children: [
            Expanded(
              child: selected == null
                  ? BrickButton(
                      label: l10n.signAdd,
                      icon: Icons.draw_outlined,
                      variant: BrickButtonVariant.secondary,
                      expand: true,
                      onPressed: page == null ? null : () => _add(context, ref),
                    )
                  : BrickButton(
                      label: l10n.signRemove,
                      icon: Icons.delete_outline,
                      variant: BrickButtonVariant.secondary,
                      expand: true,
                      onPressed: () => controller.remove(selected),
                    ),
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
