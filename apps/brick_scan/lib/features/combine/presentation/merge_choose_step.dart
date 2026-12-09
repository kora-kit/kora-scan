import 'package:brick_scan/features/combine/domain/merge_plan.dart';
import 'package:brick_scan/features/combine/presentation/page_strip.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class MergeChooseStep extends StatefulWidget {
  const new({
    required this.groups,
    required this.chosen,
    required this.query,
    required this.onQuery,
    required this.onToggle,
    super.key,
  });

  final List<MergeGroup> groups;
  final List<String> chosen;
  final String query;
  final ValueChanged<String> onQuery;
  final ValueChanged<String> onToggle;

  @override
  State<MergeChooseStep> createState() => _MergeChooseStepState();
}

class _MergeChooseStepState extends State<MergeChooseStep> {
  final _folded = <String?>{};

  void _fold(String? folderId) => setState(() {
    if (!_folded.remove(folderId)) _folded.add(folderId);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.page,
        vertical: spacing.sm,
      ),
      children: [
        BrickSearchField(
          hint: l10n.exportMergeSearch,
          onChanged: widget.onQuery,
          onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          clearLabel: l10n.exportMergeSearchClear,
        ),
        SizedBox(height: spacing.md),
        if (widget.groups.isEmpty)
          BrickEmptyState(
            icon: Icons.search_off_rounded,
            title: l10n.exportMergeNoMatch,
          ),
        for (final group in widget.groups) ...[
          _FolderHeader(
            group: group,
            folded: _folded.contains(group.folderId),
            onTap: () => _fold(group.folderId),
          ),
          if (!_folded.contains(group.folderId))
            for (final document in group.documents)
              Padding(
                padding: EdgeInsets.only(bottom: spacing.sm),
                child: MergeCandidateCard(
                  document: document,
                  folderName: group.folderName,
                  order: widget.chosen.indexOf(document.id),
                  onToggle: () => widget.onToggle(document.id),
                ),
              ),
        ],
      ],
    );
  }
}

class _FolderHeader extends StatelessWidget {
  const new({required this.group, required this.folded, required this.onTap});

  final MergeGroup group;
  final bool folded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = group.folderName ?? l10n.exportMergeNoFolder;
    final count = group.documents.length;
    return Semantics(
      button: true,
      expanded: !folded,
      label: l10n.exportMergeFolderLabel(name, count),
      excludeSemantics: true,
      child: BrickSectionHeader(
        title: name,
        detail: l10n.exportMergeFolderCount(count),
        actionLabel: folded ? l10n.exportMergeUnfold : l10n.exportMergeFold,
        onAction: onTap,
      ),
    );
  }
}

class MergeCandidateCard extends StatelessWidget {
  const new({
    required this.document,
    required this.folderName,
    required this.order,
    required this.onToggle,
    super.key,
  });

  final ScanDocument document;
  final String? folderName;
  final int order;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final chosen = order >= 0;
    final folder = folderName ?? l10n.exportMergeNoFolder;
    return BrickCard(
      tone: chosen ? BrickCardTone.tinted : BrickCardTone.raised,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            checked: chosen,
            child: BrickPressable(
              onTap: onToggle,
              onLongPress: onToggle,
              haptic: BrickHapticKind.selection,
              semanticLabel: l10n.exportMergeRowLabel(
                document.title,
                document.pageCount,
                folder,
              ),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: BrickCheckbox(
                      value: chosen,
                      onChanged: (_) => onToggle(),
                      shape: BrickCheckboxShape.circle,
                    ),
                  ),
                  SizedBox(width: spacing.sm),
                  Expanded(
                    child: _Titles(
                      title: document.title,
                      detail: l10n.documentsPageCount(document.pageCount),
                    ),
                  ),
                  if (chosen)
                    BrickBadge(
                      label: l10n.exportMergePosition(order + 1),
                      tone: BrickBadgeTone.info,
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: spacing.sm),
          PageStrip(
            documentId: document.id,
            title: document.title,
            pageCount: document.pageCount,
            onChoose: chosen ? null : onToggle,
          ),
        ],
      ),
    );
  }
}

class _Titles extends StatelessWidget {
  const new({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: tokens.typography.heading),
          Text(
            detail,
            style: tokens.typography.footnote.copyWith(
              color: tokens.colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
