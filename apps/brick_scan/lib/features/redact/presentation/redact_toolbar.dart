import 'package:brick_scan/features/redact/domain/redact_box.dart';
import 'package:brick_scan/features/redact/presentation/redact_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RedactToolbar extends ConsumerWidget {
  const new({
    required this.documentId,
    required this.pageId,
    required this.pageIndex,
    required this.pageCount,
    required this.title,
    super.key,
  });

  final String documentId;
  final String pageId;
  final int pageIndex;
  final int pageCount;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = redactControllerProvider(documentId);
    final redact = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final selected = redact.selected;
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
                      label: l10n.redactAdd,
                      icon: Icons.add_box_outlined,
                      variant: BrickButtonVariant.secondary,
                      expand: true,
                      onPressed: () =>
                          controller.add(RedactBox.centred(pageId)),
                    )
                  : BrickButton(
                      label: l10n.redactRemove,
                      icon: Icons.delete_outline,
                      variant: BrickButtonVariant.secondary,
                      expand: true,
                      onPressed: () => controller.remove(selected),
                    ),
            ),
            SizedBox(width: spacing.sm),
            Expanded(
              child: BrickButton(
                label: l10n.redactSave,
                expand: true,
                onPressed: redact.boxes.isEmpty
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
