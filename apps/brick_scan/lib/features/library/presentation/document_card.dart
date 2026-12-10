import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/presentation/document_menu.dart';
import 'package:brick_scan/features/library/presentation/document_thumbnail.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/library/presentation/library_drag.dart';
import 'package:brick_scan/features/library/presentation/library_items.dart';
import 'package:brick_scan/features/library/presentation/library_tools.dart';
import 'package:brick_scan/features/library/presentation/selection_semantics.dart';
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
    required this.scope,
    this.grid = false,
    super.key,
  });

  final ScanDocument document;
  final String folderName;
  final bool showFolder;
  final LibraryScope scope;
  final bool grid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selection = ref.watch(librarySelectionProvider);
    final selecting = selection != null;
    final selected = selection?.contains(document.id) ?? false;
    void toggle() =>
        ref.read(librarySelectionProvider.notifier).toggle(document.id);
    void start() =>
        ref.read(librarySelectionProvider.notifier).start(document.id);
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
            onSelect: selecting ? null : start,
          )
        : _Row(
            document: document,
            folderName: folderName,
            folder: showFolder ? folderName : null,
            selected: selected,
            onSelect: selecting ? null : start,
          );
    final dragged = ref.watch(
      libraryDragProvider.select(
        (drag) => drag?.documents.any((moving) => moving.id == document.id),
      ),
    );
    final motion = context.brick.motion;
    return LibraryItemAnchor(
      id: document.id,
      child: AnimatedOpacity(
        opacity: dragged ?? false ? motion.pressOpacity : 1,
        duration: motion.fast,
        curve: motion.curve,
        child: Semantics(
          selected: selecting ? selected : null,
          customSemanticsActions: selecting
              ? selectionSemanticsActions(
                  context,
                  ref,
                  document: document,
                  selection: selection,
                  scope: scope,
                )
              : {
                  CustomSemanticsAction(
                    label: l10n.librarySelectTitle(document.title),
                  ): start,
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
                : () =>
                      runLibraryTool(context, ref, LibraryTool.open, document),
            child: body,
          ),
        ),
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
    required this.onSelect,
  });

  final ScanDocument document;
  final String folderName;
  final String? folder;
  final bool selected;
  final VoidCallback? onSelect;

  bool get selecting => onSelect == null;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return Row(
      children: [
        DocumentThumbnail(document: document),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_Texts(document: document, folder: folder)],
          ),
        ),
        if (selecting) ...[
          SizedBox(width: spacing.xs),
          _Check(
            id: document.id,
            title: document.title,
            selected: selected,
            onSelect: onSelect,
          ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const new({
    required this.document,
    required this.folderName,
    required this.selected,
    required this.onSelect,
  });

  final ScanDocument document;
  final String folderName;
  final bool selected;
  final VoidCallback? onSelect;

  bool get selecting => onSelect == null;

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
              if (selecting)
                _Check(
                  id: document.id,
                  title: document.title,
                  selected: selected,
                  onSelect: onSelect,
                ),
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
          ],
        ),
      ],
    );
  }
}

class _Check extends StatelessWidget {
  const new({
    required this.id,
    required this.title,
    required this.selected,
    required this.onSelect,
  });

  final String id;
  final String title;
  final bool selected;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final onSelect = this.onSelect;
    return LibraryItemAnchor(
      id: id,
      circle: true,
      child: ExcludeSemantics(
        excluding: onSelect == null,
        child: BrickCheckbox(
          value: selected,
          semanticLabel: AppLocalizations.of(context).librarySelectTitle(title),
          onChanged: onSelect == null ? null : (_) => onSelect(),
          shape: BrickCheckboxShape.circle,
        ),
      ),
    );
  }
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
            Text(
              l10n.libraryChanged(document.changedAt.toLocal()),
              style: meta,
            ),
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
