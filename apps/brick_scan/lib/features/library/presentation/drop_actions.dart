import 'package:brick_scan/features/library/presentation/delete_documents.dart';
import 'package:brick_scan/features/library/presentation/folder_name_sheet.dart';
import 'package:brick_scan/features/library/presentation/library_actions.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/library_drag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> completeDrop(
  BuildContext context,
  WidgetRef ref,
  LibraryDragState drag,
) async {
  final actions = ref.read(libraryActionsProvider.notifier);
  switch (drag.over) {
    case null:
      return;
    case DropInFolder(:final id, :final name):
      await actions.move(drag.documents, folderId: id, folderName: name);
    case DropInNewFolder():
      final tree = ref.read(folderTreeProvider);
      final here = tree.byId(ref.read(libraryScopeChoiceProvider).folderId);
      final made = await FolderNameSheet.showCreate(
        context,
        parent: here != null && tree.canHoldSubfolder(here) ? here : null,
      );
      if (made == null) return;
      await actions.move(
        drag.documents,
        folderId: made.id,
        folderName: made.name,
      );
    case DropInBin():
      await confirmDeleteDocuments(context, ref, drag.documents);
  }
}
