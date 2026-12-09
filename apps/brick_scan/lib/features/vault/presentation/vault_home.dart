import 'dart:async';

import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/presentation/folder_actions.dart';
import 'package:brick_scan/features/vault/presentation/folder_name_sheet.dart';
import 'package:brick_scan/features/vault/presentation/vault_documents.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class VaultHome extends StatefulWidget {
  const new({required this.folders, super.key});

  final List<ScanFolder> folders;

  @override
  State<VaultHome> createState() => _VaultHomeState();
}

class _VaultHomeState extends State<VaultHome> {
  String? _folderId;

  ScanFolder? get _selected {
    for (final folder in widget.folders) {
      if (folder.id == _folderId) return folder;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final selected = _selected;
    final folderId = selected?.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.md + spacing.xs,
            spacing.md,
            spacing.md,
            spacing.sm,
          ),
          child: const _Header(),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
          child: BrickSearchBar(
            hint: l10n.vaultSearchHint,
            onTap: () => context.push(AppRoutes.searchLocation(folderId)),
          ),
        ),
        SizedBox(height: spacing.sm),
        BrickPillBar<String?>(
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
          pills: [
            BrickPill(
              value: null,
              label: l10n.vaultUnfiled,
              icon: Icons.inbox_outlined,
            ),
            for (final folder in widget.folders)
              BrickPill(value: folder.id, label: folder.name),
          ],
          selected: folderId,
          onChanged: (id) => setState(() => _folderId = id),
          onLongPress: (id) {
            for (final folder in widget.folders) {
              if (folder.id == id) {
                unawaited(showFolderActions(context, folder));
              }
            }
          },
          trailing: BrickIconButton(
            icon: Icons.create_new_folder_outlined,
            label: l10n.vaultNewFolder,
            onPressed: () => FolderNameSheet.showCreate(context),
          ),
        ),
        if (widget.folders.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md + spacing.xs,
              vertical: spacing.xs,
            ),
            child: Text(
              l10n.vaultEmptyTitle,
              style: context.brick.typography.mono.copyWith(
                color: context.brick.colors.muted,
              ),
            ),
          ),
        SizedBox(height: spacing.sm),
        Expanded(
          child: VaultDocuments(
            folderId: folderId,
            folderName: selected?.name ?? l10n.vaultUnfiled,
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.vaultHomeTitle,
                  style: tokens.typography.title.copyWith(
                    color: tokens.colors.onSurface,
                  ),
                ),
                Text(
                  l10n.vaultHomeSubtitle,
                  style: tokens.typography.mono.copyWith(
                    color: tokens.colors.success,
                  ),
                ),
              ],
            ),
          ),
        ),
        BrickIconButton(
          icon: Icons.delete_outline,
          label: l10n.trashOpen,
          onPressed: () => context.push(AppRoutes.recentlyDeleted),
        ),
        BrickIconButton(
          icon: Icons.tune_rounded,
          label: l10n.settingsOpen,
          onPressed: () => context.push(AppRoutes.settings),
        ),
      ],
    );
  }
}
