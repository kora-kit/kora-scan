import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class TrashSummary extends StatelessWidget {
  const new({required this.items, super.key});

  final List<DeletedScan> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final soonest = items
        .map((item) => item.daysLeft)
        .reduce((a, b) => a < b ? a : b);
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.libraryTrashLead(keepDeletedDays),
            style: tokens.typography.subheadline.copyWith(
              color: tokens.colors.muted,
            ),
          ),
          SizedBox(height: tokens.spacing.sm),
          BrickStatGroup(
            stats: [
              BrickStat(
                label: l10n.libraryTrashItems,
                value: '${items.length}',
              ),
              BrickStat(
                label: l10n.libraryTrashSoonest,
                value: l10n.libraryTrashSoonestDays(soonest),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DeletedList extends StatelessWidget {
  const new({
    required this.items,
    required this.selection,
    required this.onOpen,
    required this.onToggle,
    super.key,
  });

  final List<DeletedScan> items;
  final Set<String>? selection;
  final ValueChanged<DeletedScan> onOpen;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selection = this.selection;
    return ListView(
      children: [
        TrashSummary(items: items),
        BrickListSection(
          children: [
            for (final item in items)
              if (selection == null)
                BrickListItem(
                  key: ValueKey(item.document.id),
                  icon: Icons.description_outlined,
                  title: item.document.title,
                  subtitle: l10n.trashDaysLeft(item.daysLeft),
                  onTap: () => onOpen(item),
                )
              else
                BrickCheckItem(
                  key: ValueKey(item.document.id),
                  icon: Icons.description_outlined,
                  title: item.document.title,
                  subtitle: l10n.trashDaysLeft(item.daysLeft),
                  value: selection.contains(item.document.id),
                  onChanged: (_) => onToggle(item.document.id),
                ),
          ],
        ),
      ],
    );
  }
}
