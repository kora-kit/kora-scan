import 'package:brick_scan/features/combine/presentation/merge_sheet.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_title_sheet.dart';
import 'package:brick_scan/features/export/presentation/export_sheet.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/presentation/delete_documents.dart';
import 'package:brick_scan/features/library/presentation/document_menu.dart';
import 'package:brick_scan/features/library/presentation/library_actions.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/move_documents_sheet.dart';
import 'package:brick_scan/features/library/presentation/selection_documents.dart';
import 'package:brick_scan/features/library/presentation/selection_menu.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SelectionBar extends ConsumerWidget {
  const new({
    required this.selection,
    required this.scope,
    required this.folderNames,
    super.key,
  });

  final Set<String> selection;
  final LibraryScope scope;
  final Map<String?, String> folderNames;

  Future<void> _more(
    BuildContext context,
    WidgetRef ref,
    List<ScanDocument> documents,
  ) async {
    if (documents.length != 1) {
      return await showSelectionMenu(
        context,
        ref,
        documents,
        visibleIds: visibleDocumentIds(ref, scope),
      );
    }
    final document = documents.single;
    final selection = ref.read(librarySelectionProvider.notifier);
    await showDocumentMenu(
      context,
      ref,
      document,
      folderName: folderNames[document.folderId] ?? '',
    );
    selection.end();
  }

  void _explain(BuildContext context, String message) => BrickToast.show(
    context,
    message: message,
    icon: Icons.info_outline,
    live: true,
  );

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    ScanDocument document,
  ) async {
    final selection = ref.read(librarySelectionProvider.notifier);
    final kept = ref.listenManual(
      documentControllerProvider(document.id),
      (_, _) {},
    );
    await DocumentTitleSheet.show(context, document);
    kept.close();
    selection.end();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final count = selection.length;
    ref
      ..watch(libraryDocumentsProvider(const LibraryScope.every()))
      ..watch(libraryEntriesProvider(scope));
    List<ScanDocument> chosen() =>
        selectedDocuments(ref, selection, scope: scope);
    final unpin =
        count > 0 && chosen().every((document) => document.pinnedAt != null);
    return _OneRow(
      children: [
        _Action(
          icon: Icons.drive_file_move_outline,
          label: l10n.libraryActionMove,
          semantic: l10n.libraryMoveCount(count),
          onPressed: count == 0
              ? null
              : () => showMoveDocuments(context, chosen()),
        ),
        if (count == 1)
          _Action(
            icon: Icons.edit_outlined,
            label: l10n.documentToolRename,
            semantic: l10n.documentToolRename,
            onPressed: () => _rename(context, ref, chosen().single),
          )
        else
          _Action(
            icon: Icons.merge_type_rounded,
            label: l10n.libraryActionMerge,
            semantic: l10n.libraryMergeCount(count),
            onPressed: count < 2
                ? () => _explain(context, l10n.libraryMergeNeedsTwo)
                : () => MergeSheet.showMany(context, [
                    for (final document in chosen()) document.id,
                  ]),
          ),
        _Action(
          icon: Icons.ios_share_rounded,
          label: l10n.libraryActionShare,
          semantic: l10n.libraryShareCount(count),
          onPressed: count == 0
              ? null
              : () => ExportSheet.showMany(context, chosen()),
        ),
        _Action(
          icon: unpin ? Icons.push_pin_rounded : Icons.push_pin_outlined,
          label: unpin ? l10n.libraryUnpin : l10n.libraryPin,
          semantic: unpin
              ? l10n.libraryUnpinCount(count)
              : l10n.libraryPinCount(count),
          onPressed: count == 0
              ? null
              : () => ref
                    .read(libraryActionsProvider.notifier)
                    .pin(chosen(), pinned: !unpin),
        ),
        _Action(
          icon: Icons.delete_outline_rounded,
          label: l10n.libraryActionDelete,
          semantic: l10n.libraryDeleteCount(count),
          danger: true,
          onPressed: count == 0
              ? null
              : () => confirmDeleteDocuments(context, ref, chosen()),
        ),
        if (count > 0)
          _Action(
            icon: Icons.more_horiz_rounded,
            label: l10n.libraryActionMore,
            semantic: count == 1 && chosen().length == 1
                ? l10n.libraryMoreFor(chosen().single.title)
                : l10n.libraryMoreForCount(count),
            onPressed: () => _more(context, ref, chosen()),
          ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.semantic,
    required this.onPressed,
    this.danger = false,
  });

  final bool danger;
  final IconData icon;
  final String label;
  final String semantic;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semantic,
    excludeSemantics: true,
    button: true,
    enabled: onPressed != null,
    onTap: onPressed,
    child: BrickRoundButton(
      icon: icon,
      label: label,
      tone: danger ? BrickRoundTone.danger : BrickRoundTone.neutral,
      onPressed: onPressed,
    ),
  );
}

class _OneRow extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => FittedBox(
      fit: BoxFit.scaleDown,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: constraints.maxWidth),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    ),
  );
}
