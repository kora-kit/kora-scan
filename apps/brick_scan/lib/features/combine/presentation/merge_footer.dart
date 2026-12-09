import 'package:brick_scan/features/combine/domain/merge_plan.dart';
import 'package:brick_scan/features/combine/presentation/merge_controller.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class MergeFooter extends StatelessWidget {
  const new({
    required this.merge,
    required this.known,
    required this.title,
    required this.onNext,
    required this.onMerge,
    super.key,
  });

  final MergeState merge;
  final Map<String, ScanDocument> known;
  final String title;
  final VoidCallback onNext;
  final ValueChanged<String?> onMerge;

  String? get _folderId => merge.folderPicked
      ? merge.folderId
      : known[merge.chosen.firstOrNull]?.folderId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final count = merge.chosen.length;
    final pages = mergedPageCount(merge.chosen, known);
    final enough = count >= 2;
    final overLimit = pages > maxMergedPages;
    final ordering = merge.step == MergeStep.order;
    final reason = !enough
        ? l10n.exportMergeChooseTwo
        : ordering && overLimit
        ? l10n.exportMergeOverLimit(maxMergedPages)
        : ordering && !titleFits(title)
        ? l10n.combineInvalidTitle
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FooterLine(
          text: ordering
              ? l10n.exportMergedPages(pages)
              : l10n.exportMergeChosen(count, pages),
        ),
        if (reason != null) _FooterLine(text: reason, problem: true),
        SizedBox(height: spacing.sm),
        if (ordering)
          BrickButton(
            label: l10n.exportMergeAction(count),
            icon: Icons.merge_rounded,
            expand: true,
            onPressed: reason == null ? () => onMerge(_folderId) : null,
          )
        else
          BrickButton(
            label: l10n.exportMergeNext(count),
            icon: Icons.arrow_forward_rounded,
            expand: true,
            onPressed: enough ? onNext : null,
          ),
      ],
    );
  }
}

class _FooterLine extends StatelessWidget {
  const new({required this.text, this.problem = false});

  final String text;
  final bool problem;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (problem) ...[
            Icon(
              Icons.info_outline_rounded,
              size: tokens.spacing.md,
              color: tokens.colors.danger,
            ),
            SizedBox(width: tokens.spacing.xs),
          ],
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: tokens.typography.footnote.copyWith(
                color: problem ? tokens.colors.danger : tokens.colors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
