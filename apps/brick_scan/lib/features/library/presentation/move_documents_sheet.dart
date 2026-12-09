import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/library/presentation/folder_name_sheet.dart';
import 'package:brick_scan/features/library/presentation/library_actions.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef _Target = ({String? id, String name});

Future<void> showMoveDocuments(
  BuildContext context,
  List<ScanDocument> documents,
) async {
  if (documents.isEmpty) return;
  final target = await BrickBottomSheet.show<_Target>(
    context: context,
    title: AppLocalizations.of(context).libraryMoveTitle(documents.length),
    grouped: true,
    builder: (_) => _MoveSheet(documents: documents),
  );
  if (target == null || !context.mounted) return;
  await ProviderScope.containerOf(context)
      .read(libraryActionsProvider.notifier)
      .move(documents, folderId: target.id, folderName: target.name);
}

class _MoveSheet extends ConsumerWidget {
  const new({required this.documents});

  final List<ScanDocument> documents;

  bool _allIn(String? folderId) =>
      documents.every((document) => document.folderId == folderId);

  Future<void> _newFolder(BuildContext context) async {
    final folder = await FolderNameSheet.showCreate(context);
    if (folder != null && context.mounted) {
      Navigator.of(context).pop<_Target>((id: folder.id, name: folder.name));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final counts = ref.watch(folderCountsProvider);
    final folders = switch (ref.watch(vaultControllerProvider)) {
      AsyncData(value: Ok(:final value)) => value,
      _ => const <ScanFolder>[],
    };
    return BrickListSection(
      children: [
        _TargetRow(
          target: (id: null, name: l10n.libraryNoFolder),
          icon: Icons.inbox_outlined,
          detail: l10n.libraryDocumentCount(counts[null] ?? 0),
          current: _allIn(null),
          currentLabel: l10n.libraryCurrentFolder,
        ),
        for (final folder in folders)
          _TargetRow(
            target: (id: folder.id, name: folder.name),
            icon: Icons.folder_outlined,
            detail: l10n.libraryDocumentCount(counts[folder.id] ?? 0),
            current: _allIn(folder.id),
            currentLabel: l10n.libraryCurrentFolder,
          ),
        BrickListItem(
          title: l10n.libraryMoveNewFolder,
          icon: Icons.create_new_folder_outlined,
          hue: BrickHue.accent,
          onTap: () => _newFolder(context),
        ),
      ],
    );
  }
}

class _TargetRow extends StatelessWidget {
  const new({
    required this.target,
    required this.icon,
    required this.detail,
    required this.current,
    required this.currentLabel,
  });

  final _Target target;
  final IconData icon;
  final String detail;
  final bool current;
  final String currentLabel;

  @override
  Widget build(BuildContext context) {
    return BrickListItem(
      title: target.name,
      subtitle: current
          ? AppLocalizations.of(context).libraryDetailPair(currentLabel, detail)
          : detail,
      icon: icon,
      muted: current,
      onTap: current ? null : () => Navigator.of(context).pop(target),
    );
  }
}
