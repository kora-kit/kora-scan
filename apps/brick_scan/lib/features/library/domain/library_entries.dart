import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:brick_scan/features/library/domain/title_fold.dart';

sealed class LibraryEntry {
  const new();
}

final class MonthEntry extends LibraryEntry {
  const new(this.month);

  final DateTime month;
}

final class PinnedEntry extends LibraryEntry {
  const new();
}

final class DocumentEntry extends LibraryEntry {
  const new(this.document);

  final ScanDocument document;
}

DateTime _created(ScanDocument document) =>
    document.createdAt ?? document.changedAt;

DateTime _dateOf(ScanDocument document, LibraryOrder order) =>
    order == LibraryOrder.created ? _created(document) : document.changedAt;

List<ScanDocument> orderDocuments(
  Iterable<ScanDocument> documents,
  LibraryView view,
) {
  final folded = {for (final d in documents) d.id: foldTitle(d.title)};
  int byKey(ScanDocument a, ScanDocument b) {
    final compared = switch (view.order) {
      LibraryOrder.title => folded[a.id]!.compareTo(folded[b.id]!),
      LibraryOrder.changed => a.changedAt.compareTo(b.changedAt),
      LibraryOrder.created => _created(a).compareTo(_created(b)),
    };
    return view.ascending ? compared : -compared;
  }

  return [...documents]..sort((a, b) {
    final first = byKey(a, b);
    if (first != 0) return first;
    final created = _created(b).compareTo(_created(a));
    return created != 0 ? created : a.id.compareTo(b.id);
  });
}

List<LibraryEntry> arrangeDocuments(
  Iterable<ScanDocument> documents,
  LibraryView view,
) {
  final pinned = [
    for (final d in documents)
      if (d.pinnedAt != null) d,
  ]..sort((a, b) => b.pinnedAt!.compareTo(a.pinnedAt!));
  final ordered = orderDocuments(
    documents.where((d) => d.pinnedAt == null),
    view,
  );
  final entries = <LibraryEntry>[
    if (pinned.isNotEmpty) const PinnedEntry(),
    for (final d in pinned) DocumentEntry(d),
  ];
  if (!view.showsMonths) {
    return entries..addAll([for (final d in ordered) DocumentEntry(d)]);
  }
  DateTime? current;
  for (final document in ordered) {
    final date = _dateOf(document, view.order).toLocal();
    final month = DateTime(date.year, date.month);
    if (month != current) {
      entries.add(MonthEntry(month));
      current = month;
    }
    entries.add(DocumentEntry(document));
  }
  return entries;
}
