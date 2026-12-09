import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/library/presentation/document_menu.dart';
import 'package:brick_scan/features/library/presentation/document_quick_tools.dart';
import 'package:brick_scan/features/library/presentation/document_thumbnail.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/library_tools.dart';
import 'package:brick_scan/features/text/presentation/document_text_chip.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DocumentCard extends ConsumerWidget {
  const new({
    required this.document,
    required this.folderName,
    required this.showFolder,
    this.grid = false,
    super.key,
  });

  final ScanDocument document;
  final String folderName;
  final bool showFolder;
  final bool grid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selection = ref.watch(librarySelectionProvider);
    final selecting = selection != null;
    final selected = selection?.contains(document.id) ?? false;
    void toggle() =>
        ref.read(librarySelectionProvider.notifier).toggle(document.id);
    final label = selecting
        ? (selected
              ? l10n.librarySelected(document.title)
              : l10n.libraryNotSelected(document.title))
        : l10n.libraryRowLabel(
            document.title,
            l10n.libraryPages(document.pageCount),
            document.changedAt,
          );
    final described = document.pinnedAt == null
        ? label
        : l10n.libraryPinnedLabel(label);
    final body = grid
        ? _Tile(
            document: document,
            folderName: folderName,
            selected: selected,
            selecting: selecting,
          )
        : _Row(
            document: document,
            folderName: folderName,
            folder: showFolder ? folderName : null,
            selected: selected,
            selecting: selecting,
          );
    return Semantics(
      selected: selecting ? selected : null,
      customSemanticsActions: selecting
          ? null
          : {
              CustomSemanticsAction(
                label: l10n.libraryMoreFor(document.title),
              ): () => showDocumentMenu(
                context,
                ref,
                document,
                folderName: folderName,
              ),
            },
      child: BrickCard(
        key: ValueKey(document.id),
        tone: selected ? BrickCardTone.tinted : BrickCardTone.raised,
        semanticLabel: described,
        padding: EdgeInsets.all(context.brick.spacing.sm),
        onTap: selecting
            ? toggle
            : () => runLibraryTool(context, ref, LibraryTool.open, document),
        onLongPress: selecting
            ? toggle
            : () => showDocumentMenu(
                context,
                ref,
                document,
                folderName: folderName,
              ),
        child: body,
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const new({
    required this.document,
    required this.folderName,
    required this.folder,
    required this.selected,
    required this.selecting,
  });

  final ScanDocument document;
  final String folderName;
  final String? folder;
  final bool selected;
  final bool selecting;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return Row(
      children: [
        if (selecting) ...[
          _Check(selected: selected),
          SizedBox(width: spacing.sm),
        ],
        DocumentThumbnail(document: document),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Texts(document: document, folder: folder),
              if (!selecting)
                DocumentQuickTools(document: document, folderName: folderName),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const new({
    required this.document,
    required this.folderName,
    required this.selected,
    required this.selecting,
  });

  final ScanDocument document;
  final String folderName;
  final bool selected;
  final bool selecting;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: DocumentThumbnail(
            document: document,
            large: true,
            badges: [
              if (selecting) _Check(selected: selected),
              if (document.pinnedAt != null) const _PinMark(),
            ],
          ),
        ),
        SizedBox(height: tokens.spacing.xs),
        Row(
          children: [
            Expanded(
              child: Text(
                document.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.subheadline.copyWith(
                  color: tokens.colors.onSurface,
                ),
              ),
            ),
            if (!selecting)
              DocumentQuickTools(
                document: document,
                folderName: folderName,
                compact: true,
              ),
          ],
        ),
      ],
    );
  }
}

class _Check extends StatelessWidget {
  const new({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: BrickCheckbox(
      value: selected,
      onChanged: null,
      shape: BrickCheckboxShape.circle,
    ),
  );
}

class _Texts extends StatelessWidget {
  const new({required this.document, required this.folder});

  final ScanDocument document;
  final String? folder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final folder = this.folder;
    final meta = tokens.typography.footnote.copyWith(
      color: tokens.colors.muted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          document.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.heading.copyWith(
            color: tokens.colors.onSurface,
          ),
        ),
        SizedBox(height: tokens.spacing.xxs),
        Wrap(
          spacing: tokens.spacing.sm,
          runSpacing: tokens.spacing.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (document.pinnedAt != null) const _PinMark(),
            Text(l10n.libraryChanged(document.changedAt), style: meta),
            BrickBadge(label: l10n.libraryPages(document.pageCount)),
            if (folder != null)
              BrickBadge(label: folder, icon: Icons.folder_outlined),
            DocumentTextChip(documentId: document.id),
          ],
        ),
      ],
    );
  }
}

class _PinMark extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: BrickBadge(
      label: AppLocalizations.of(context).libraryPinnedMark,
      icon: Icons.push_pin_outlined,
    ),
  );
}
