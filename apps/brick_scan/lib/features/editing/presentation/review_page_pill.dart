import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class ReviewPagePill extends StatelessWidget {
  const new({
    required this.page,
    required this.count,
    required this.plain,
    required this.onGo,
    required this.onPlain,
    super.key,
  });

  final ScanPage page;
  final int count;
  final bool plain;
  final ValueChanged<int> onGo;
  final ValueChanged<bool> onPlain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final number = page.position + 1;
    final comparable =
        page.look != PageLook.original && page.card == null && !page.fromPdf;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: tokens.spacing.xs,
        runSpacing: tokens.spacing.xxs,
        children: [
          BrickIconButton(
            icon: Icons.chevron_left_rounded,
            label: l10n.editingPreviousPage,
            onPressed: number > 1 ? () => onGo(-1) : null,
          ),
          BrickBadge(label: l10n.reviewPageOf(number, count)),
          BrickIconButton(
            icon: Icons.chevron_right_rounded,
            label: l10n.editingNextPage,
            onPressed: number < count ? () => onGo(1) : null,
          ),
          BrickBadge(
            label: l10n.pageLook(page.look),
            tone: BrickBadgeTone.info,
          ),
          if (page.flattened)
            BrickBadge(
              label: l10n.flattenAfterLabel,
              icon: Icons.waves_outlined,
            ),
          if (page.fromPdf)
            BrickBadge(label: l10n.editingPdfNote, icon: Icons.info_outline),
          if (comparable)
            GestureDetector(
              onLongPressStart: (_) => onPlain(true),
              onLongPressEnd: (_) => onPlain(false),
              child: BrickChip(
                label: l10n.saveScanCompare,
                icon: Icons.compare_rounded,
                selected: plain,
                onTap: () => onPlain(!plain),
              ),
            ),
        ],
      ),
    );
  }
}
