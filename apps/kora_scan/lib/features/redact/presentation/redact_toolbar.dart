import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/redact/domain/redact_box.dart';
import 'package:kora_scan/features/redact/presentation/redact_controller.dart';
import 'package:kora_scan/features/redact/presentation/redact_find_sheet.dart';
import 'package:kora_scan/features/sign/presentation/page_switcher.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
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
    final spacing = context.kora.spacing;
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
        _FindRow(redact: redact, controller: controller),
        SizedBox(height: spacing.sm),
        Row(
          children: [
            Expanded(
              child: selected == null
                  ? KoraButton(
                      label: l10n.redactAdd,
                      icon: Icons.add_box_outlined,
                      variant: KoraButtonVariant.secondary,
                      expand: true,
                      onPressed: () =>
                          controller.add(RedactBox.centred(pageId)),
                    )
                  : KoraButton(
                      label: l10n.redactRemove,
                      icon: Icons.delete_outline,
                      variant: KoraButtonVariant.secondary,
                      expand: true,
                      onPressed: () => controller.remove(selected),
                    ),
            ),
            SizedBox(width: spacing.sm),
            Expanded(
              child: KoraButton(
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

class _FindRow extends StatelessWidget {
  const new({required this.redact, required this.controller});

  final RedactState redact;
  final RedactController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (redact.found case final found?) ...[
          SizedBox(height: spacing.sm),
          KoraStatusBanner(
            message: found.places == 0
                ? l10n.exportFindNone
                : l10n.exportFindCount(found.places, found.pages),
            tone: found.places == 0 ? KoraTone.neutral : KoraTone.warning,
            icon: Icons.manage_search_rounded,
          ),
        ],
        SizedBox(height: spacing.sm),
        Row(
          children: [
            Expanded(
              child: KoraButton(
                label: l10n.exportFindWords,
                icon: Icons.search_rounded,
                variant: KoraButtonVariant.tonal,
                expand: true,
                onPressed: () async {
                  final query = await RedactFindSheet.show(context);
                  if (query != null) await controller.findWords(query);
                },
              ),
            ),
            SizedBox(width: spacing.sm),
            KoraIconButton(
              icon: Icons.undo_rounded,
              label: l10n.exportUndo,
              onPressed: redact.history.isEmpty ? null : controller.undo,
            ),
          ],
        ),
      ],
    );
  }
}
