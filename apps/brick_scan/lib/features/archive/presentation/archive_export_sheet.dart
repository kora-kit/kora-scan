import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/archive/domain/archive_repository.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _Reach { everything, chosen }

const _unfiled = '';

class ArchiveExportSheet extends ConsumerStatefulWidget {
  const new({super.key});

  static Future<ArchiveScope?> show(BuildContext context) =>
      BrickBottomSheet.show<ArchiveScope>(
        context: context,
        title: AppLocalizations.of(context).archiveExportTitle,
        builder: (_) => const ArchiveExportSheet(),
      );

  @override
  ConsumerState<ArchiveExportSheet> createState() => _ArchiveExportSheetState();
}

class _ArchiveExportSheetState extends ConsumerState<ArchiveExportSheet> {
  _Reach _reach = _Reach.everything;
  final _chosen = <String>{};

  void _toggle(String id) => setState(
    () => _chosen.contains(id) ? _chosen.remove(id) : _chosen.add(id),
  );

  void _confirm() {
    final scope = switch (_reach) {
      _Reach.everything => (folderIds: null, includeUnfiled: true),
      _Reach.chosen => (
        folderIds: [
          for (final id in _chosen)
            if (id != _unfiled) id,
        ],
        includeUnfiled: _chosen.contains(_unfiled),
      ),
    };
    Navigator.of(context).pop(scope);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final folders = switch (ref.watch(vaultControllerProvider)) {
      AsyncData(value: Ok(:final value)) => value,
      _ => const <ScanFolder>[],
    };
    final ready = _reach == _Reach.everything || _chosen.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(
          message: l10n.archiveNotEncrypted,
          tone: BrickTone.warning,
          icon: Icons.lock_open_outlined,
        ),
        SizedBox(height: tokens.spacing.md),
        BrickSegmentedChoice<_Reach>(
          segments: [
            BrickSegment(
              value: _Reach.everything,
              label: l10n.archiveEverything,
            ),
            BrickSegment(
              value: _Reach.chosen,
              label: l10n.archiveChooseFolders,
            ),
          ],
          selected: _reach,
          onChanged: (reach) => setState(() => _reach = reach),
        ),
        if (_reach == _Reach.chosen)
          _FolderChoices(
            folders: folders,
            chosen: _chosen,
            unfiledLabel: l10n.vaultUnfiled,
            onToggle: _toggle,
          ),
        SizedBox(height: tokens.spacing.md),
        BrickButton(
          label: l10n.archiveExportAction,
          icon: Icons.archive_outlined,
          expand: true,
          onPressed: ready ? _confirm : null,
        ),
      ],
    );
  }
}

class _FolderChoices extends StatelessWidget {
  const new({
    required this.folders,
    required this.chosen,
    required this.unfiledLabel,
    required this.onToggle,
  });

  final List<ScanFolder> folders;
  final Set<String> chosen;
  final String unfiledLabel;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final folder in folders) (id: folder.id, name: folder.name),
      (id: _unfiled, name: unfiledLabel),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in rows)
          Semantics(
            checked: chosen.contains(row.id),
            child: BrickListItem(
              key: ValueKey('archive-${row.id}'),
              icon: chosen.contains(row.id)
                  ? Icons.check_box_outlined
                  : Icons.check_box_outline_blank,
              title: row.name,
              onTap: () => onToggle(row.id),
            ),
          ),
      ],
    );
  }
}
