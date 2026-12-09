import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/library/presentation/folder_name_sheet.dart';
import 'package:brick_scan/features/library/presentation/library_actions.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/move_target_rows.dart';
import 'package:brick_scan/features/vault/domain/folder_tree.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<MoveTarget?> pickDocumentFolder(
  BuildContext context,
  List<ScanDocument> documents, {
  String? title,
}) => BrickBottomSheet.show<MoveTarget>(
  context: context,
  title:
      title ?? AppLocalizations.of(context).libraryMoveTitle(documents.length),
  grouped: true,
  builder: (_) => _MoveSheet(documents: documents),
);

Future<void> showMoveDocuments(
  BuildContext context,
  List<ScanDocument> documents,
) async {
  if (documents.isEmpty) return;
  final target = await pickDocumentFolder(context, documents);
  if (target == null || !context.mounted) return;
  await ProviderScope.containerOf(context)
      .read(libraryActionsProvider.notifier)
      .move(documents, folderId: target.id, folderName: target.name);
}

Future<void> showMoveFolder(BuildContext context, ScanFolder folder) async {
  final target = await BrickBottomSheet.show<MoveTarget>(
    context: context,
    title: AppLocalizations.of(context).libraryMoveFolderTitle(folder.name),
    grouped: true,
    builder: (_) => _MoveSheet(folder: folder),
  );
  if (target == null || !context.mounted) return;
  await ProviderScope.containerOf(context)
      .read(libraryActionsProvider.notifier)
      .moveFolder(folder, parentId: target.id, parentName: target.name);
}

class _MoveSheet extends ConsumerStatefulWidget {
  const new({this.documents = const [], this.folder});

  final List<ScanDocument> documents;
  final ScanFolder? folder;

  @override
  ConsumerState<_MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends ConsumerState<_MoveSheet> {
  String? _at;

  bool _current(String? id) => switch (widget.folder) {
    final folder? => folder.parentId == id,
    null => widget.documents.every((document) => document.folderId == id),
  };

  bool _blocked(FolderTree tree, String id) => switch (widget.folder) {
    final folder? => tree.isWithin(id, folder.id),
    null => false,
  };

  Future<void> _newFolder(ScanFolder? parent) async {
    final folder = await FolderNameSheet.showCreate(context, parent: parent);
    if (folder != null && mounted) {
      Navigator.of(context).pop<MoveTarget>((id: folder.id, name: folder.name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final counts = ref.watch(folderCountsProvider);
    final tree = ref.watch(folderTreeProvider);
    final here = tree.byId(_at);
    final moving = widget.folder;
    final topName = moving == null
        ? l10n.libraryNoFolder
        : l10n.libraryTopLevel;
    void choose(MoveTarget target) => Navigator.of(context).pop(target);
    return BrickListSection(
      children: [
        if (here == null)
          MoveTargetRow(
            target: (id: null, name: topName),
            icon: Icons.inbox_outlined,
            detail: l10n.libraryDocumentCount(counts[null] ?? 0),
            current: _current(null),
            onChoose: choose,
          )
        else
          MoveHereRow(
            folder: here,
            parentName: tree.byId(here.parentId)?.name ?? topName,
            current: _current(here.id),
            blocked:
                _blocked(tree, here.id) ||
                (moving != null && tree.moveProblem(moving, here.id) != null),
            onUp: () => setState(() => _at = here.parentId),
            onChoose: choose,
          ),
        for (final folder in tree.children(_at))
          MoveTargetRow(
            target: (id: folder.id, name: folder.name),
            icon: Icons.folder_outlined,
            detail: l10n.libraryDocumentCount(counts[folder.id] ?? 0),
            current: _current(folder.id),
            blockedReason: _blocked(tree, folder.id)
                ? l10n.libraryCannotGoInside
                : (moving != null && tree.moveProblem(moving, folder.id) != null
                      ? l10n.libraryCannotHoldFolder(maxFolderDepth)
                      : null),
            onEnter: tree.children(folder.id).isEmpty
                ? null
                : () => setState(() => _at = folder.id),
            onChoose: choose,
          ),
        if (moving == null && (here == null || tree.canHoldSubfolder(here)))
          BrickListItem(
            title: l10n.libraryMoveNewFolder,
            icon: Icons.create_new_folder_outlined,
            hue: BrickHue.accent,
            onTap: () => _newFolder(here),
          ),
      ],
    );
  }
}
