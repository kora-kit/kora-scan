import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/domain/selection_stroke.dart';
import 'package:brick_scan/features/library/presentation/delete_documents.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/move_documents_sheet.dart';
import 'package:brick_scan/features/library/presentation/selection_documents.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Map<CustomSemanticsAction, VoidCallback> selectionSemanticsActions(
  BuildContext context,
  WidgetRef ref, {
  required ScanDocument document,
  required Set<String> selection,
  required LibraryScope scope,
}) {
  final l10n = AppLocalizations.of(context);
  final count = selection.length;
  List<ScanDocument> chosen() =>
      selectedDocuments(ref, selection, scope: scope);
  void upToHere() {
    final order = visibleDocumentIds(ref, scope);
    if (order.isEmpty) return;
    ref
        .read(librarySelectionProvider.notifier)
        .choose(
          strokeSelection(
            base: selection,
            order: order,
            from: order.firstWhere(selection.contains, orElse: () => order[0]),
            to: document.id,
            adding: true,
          ),
        );
  }

  return {
    CustomSemanticsAction(label: l10n.librarySelectUpTo(document.title)):
        upToHere,
    if (count > 0) ...{
      CustomSemanticsAction(label: l10n.libraryMoveCount(count)): () =>
          showMoveDocuments(context, chosen()),
      CustomSemanticsAction(label: l10n.libraryDeleteCount(count)): () =>
          confirmDeleteDocuments(context, ref, chosen()),
    },
  };
}
