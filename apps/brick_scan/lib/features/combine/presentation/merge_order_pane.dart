import 'package:brick_scan/features/combine/domain/merge_plan.dart';
import 'package:brick_scan/features/combine/presentation/merge_candidates.dart';
import 'package:brick_scan/features/combine/presentation/merge_controller.dart';
import 'package:brick_scan/features/combine/presentation/merge_order_step.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef _FolderChoice = ({String? id});

class MergeOrderPane extends ConsumerStatefulWidget {
  const new({
    required this.seed,
    required this.groups,
    required this.title,
    super.key,
  });

  final String seed;
  final List<MergeGroup> groups;
  final TextEditingController title;

  @override
  ConsumerState<MergeOrderPane> createState() => _MergeOrderPaneState();
}

class _MergeOrderPaneState extends ConsumerState<MergeOrderPane> {
  MergeRemoved? _removed;

  MergeControllerProvider get _provider => mergeControllerProvider(widget.seed);

  void _remove(ScanDocument document) {
    final index = ref.read(_provider.notifier).remove(document.id);
    setState(
      () => _removed = (id: document.id, title: document.title, index: index),
    );
  }

  void _undo() {
    final removed = _removed;
    if (removed == null) return;
    ref.read(_provider.notifier).restore(removed.id, removed.index);
    setState(() => _removed = null);
  }

  Future<void> _pickFolder() async {
    final l10n = AppLocalizations.of(context);
    final folders = await ref.read(mergeFoldersProvider.future);
    if (!mounted) return;
    final choice = await BrickActionSheet.show<_FolderChoice>(
      context: context,
      title: l10n.exportMergeFolder,
      actions: [
        BrickSheetAction(
          value: (id: null),
          label: l10n.exportMergeNoFolder,
          icon: Icons.home_outlined,
        ),
        for (final folder in folders)
          BrickSheetAction(
            value: (id: folder.id),
            label: folder.name,
            icon: Icons.folder_outlined,
          ),
      ],
    );
    if (choice != null) ref.read(_provider.notifier).pickFolder(choice.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final merge = ref.watch(_provider);
    final controller = ref.read(_provider.notifier);
    final known = documentsById(widget.groups);
    final documents = [for (final id in merge.chosen) ?known[id]];
    final folderId = merge.folderPicked
        ? merge.folderId
        : documents.firstOrNull?.folderId;
    final folderName = [
      for (final group in widget.groups)
        if (group.folderId == folderId) group.folderName,
    ].firstOrNull;
    final folders = ref.watch(mergeFoldersProvider).value ?? const [];
    final named = [
      for (final folder in folders)
        if (folder.id == folderId) folder.name,
    ].firstOrNull;
    return MergeOrderStep(
      documents: documents,
      title: widget.title,
      titleError: titleFits(widget.title.text)
          ? null
          : l10n.combineInvalidTitle,
      folderName: named ?? folderName ?? l10n.exportMergeNoFolder,
      removed: _removed,
      onReorder: controller.reorder,
      onMove: controller.move,
      onRemove: _remove,
      onUndo: _undo,
      onAddMore: controller.back,
      onFolder: _pickFolder,
    );
  }
}
