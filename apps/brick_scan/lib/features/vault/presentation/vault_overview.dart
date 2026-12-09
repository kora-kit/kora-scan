import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/presentation/folder_actions.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _hues = <BrickHue>[
  BrickHue.ember,
  BrickHue.cobalt,
  BrickHue.lagoon,
  BrickHue.violet,
  BrickHue.amber,
  BrickHue.rose,
];

class VaultOverview extends StatelessWidget {
  const new({required this.folders, super.key});

  final List<ScanFolder> folders;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        spacing.md,
        spacing.sm,
        spacing.md,
        spacing.xxxl + spacing.xxl,
      ),
      children: [
        BrickHero(
          label: l10n.vaultHeroLabel,
          figure: l10n.vaultHeroFolders(folders.length),
          detail: l10n.vaultHeroDetail,
          side: const BrickIllustration(icon: Icons.lock_outline),
          action: Align(
            alignment: AlignmentDirectional.centerStart,
            child: BrickStatusChip(
              label: l10n.vaultOnDevice,
              icon: Icons.shield_outlined,
              tone: BrickTone.success,
            ),
          ),
        ),
        SizedBox(height: spacing.lg),
        BrickSectionHeader(
          title: l10n.vaultFoldersSection,
          detail: folders.isEmpty ? null : '${folders.length}',
        ),
        if (folders.isEmpty)
          BrickCard(
            tone: BrickCardTone.sunken,
            child: BrickEmptyState(
              icon: Icons.folder_off_outlined,
              title: l10n.vaultEmptyTitle,
              message: l10n.vaultEmptyMessage,
            ),
          )
        else
          BrickCard(
            padding: EdgeInsets.all(spacing.xs),
            child: Column(
              children: [
                for (final (index, folder) in folders.indexed)
                  BrickListItem(
                    key: ValueKey(folder.id),
                    icon: Icons.folder_rounded,
                    hue: _hues[index % _hues.length],
                    title: folder.name,
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showFolderActions(context, folder),
                  ),
              ],
            ),
          ),
        SizedBox(height: spacing.lg),
        BrickSectionHeader(title: l10n.vaultShortcutsTitle),
        const _Shortcuts(),
      ],
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.sm,
      children: [
        _Shortcut(
          icon: Icons.inbox_outlined,
          hue: BrickHue.cobalt,
          label: l10n.vaultUnfiled,
          onTap: () => context.push(
            AppRoutes.folderLocation(id: null, name: l10n.vaultUnfiled),
          ),
        ),
        _Shortcut(
          icon: Icons.delete_outline,
          hue: BrickHue.rose,
          label: l10n.trashOpen,
          onTap: () => context.push(AppRoutes.recentlyDeleted),
        ),
        _Shortcut(
          icon: Icons.tune_rounded,
          hue: BrickHue.slate,
          label: l10n.settingsOpen,
          onTap: () => context.push(AppRoutes.settings),
        ),
      ],
    );
  }
}

class _Shortcut extends StatelessWidget {
  const new({
    required this.icon,
    required this.hue,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final BrickHue hue;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: tokens.spacing.gridTile),
      child: BrickCard(
        onTap: onTap,
        semanticLabel: label,
        padding: EdgeInsets.all(tokens.spacing.sm + tokens.spacing.xs),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrickIconTile(icon: icon, hue: hue, soft: true),
              SizedBox(width: tokens.spacing.sm),
              Flexible(child: Text(label, style: tokens.typography.label)),
            ],
          ),
        ),
      ),
    );
  }
}
