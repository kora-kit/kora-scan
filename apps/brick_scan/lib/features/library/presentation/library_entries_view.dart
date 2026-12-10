import 'package:brick_scan/features/library/domain/library_entries.dart';
import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:brick_scan/features/library/presentation/document_card.dart';
import 'package:brick_scan/features/library/presentation/library_gestures.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

typedef _Group = ({LibraryEntry? header, List<DocumentEntry> documents});

class LibraryEntriesView extends StatelessWidget {
  const new({
    required this.entries,
    required this.layout,
    required this.folderNames,
    required this.showFolder,
    required this.scope,
    this.leading,
    super.key,
  });

  final List<LibraryEntry> entries;
  final Widget? leading;
  final LibraryLayout layout;
  final Map<String?, String> folderNames;
  final bool showFolder;
  final LibraryScope scope;

  List<_Group> get _groups {
    final groups = <_Group>[];
    for (final entry in entries) {
      switch (entry) {
        case MonthEntry() || PinnedEntry():
          groups.add((header: entry, documents: []));
        case DocumentEntry():
          if (groups.isEmpty) groups.add((header: null, documents: []));
          groups.last.documents.add(entry);
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final grid = layout == LibraryLayout.grid;
    final padding = EdgeInsets.symmetric(horizontal: spacing.md);
    return LibraryGestures(
      scope: scope,
      grid: grid,
      child: CustomScrollView(
        key: const PageStorageKey('library-documents'),
        slivers: [
          if (leading case final leading?) SliverToBoxAdapter(child: leading),
          for (final group in _groups) ...[
            if (group.header case final header?)
              SliverPadding(
                padding: padding,
                sliver: SliverToBoxAdapter(child: _GroupHeader(entry: header)),
              ),
            SliverPadding(
              padding: padding.copyWith(top: spacing.xs, bottom: spacing.sm),
              sliver: grid
                  ? SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: spacing.gridTile * 2,
                        mainAxisSpacing: spacing.sm,
                        crossAxisSpacing: spacing.sm,
                        childAspectRatio: 0.74,
                      ),
                      itemCount: group.documents.length,
                      itemBuilder: (_, index) => _Card(
                        entry: group.documents[index],
                        view: this,
                        grid: true,
                      ),
                    )
                  : SliverList.separated(
                      itemCount: group.documents.length,
                      separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
                      itemBuilder: (_, index) =>
                          _Card(entry: group.documents[index], view: this),
                    ),
            ),
          ],
          SliverToBoxAdapter(child: SizedBox(height: spacing.xxxl)),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const new({required this.entry, required this.view, this.grid = false});

  final DocumentEntry entry;
  final LibraryEntriesView view;
  final bool grid;

  @override
  Widget build(BuildContext context) {
    final document = entry.document;
    return DocumentCard(
      document: document,
      folderName: view.folderNames[document.folderId] ?? '',
      showFolder: view.showFolder && document.folderId != null,
      scope: view.scope,
      grid: grid,
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const new({required this.entry});

  final LibraryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      header: true,
      child: BrickSectionHeader(
        title: switch (entry) {
          MonthEntry(:final month) => l10n.libraryMonth(month),
          _ => l10n.libraryPinned,
        },
      ),
    );
  }
}
