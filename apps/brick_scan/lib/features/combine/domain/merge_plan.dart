import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';

const maxMergedPages = 200;

typedef MergeGroup = ({
  String? folderId,
  String? folderName,
  List<ScanDocument> documents,
});

List<String> seedIds(String seed) => [
  for (final id in seed.split(','))
    if (id.isNotEmpty) id,
];

String mergeSeed(Iterable<String> ids) => ids.join(',');

Map<String, ScanDocument> documentsById(List<MergeGroup> groups) => {
  for (final group in groups)
    for (final document in group.documents) document.id: document,
};

int mergedPageCount(List<String> chosen, Map<String, ScanDocument> known) =>
    chosen.fold(0, (sum, id) => sum + (known[id]?.pageCount ?? 0));

List<MergeGroup> filterGroups(List<MergeGroup> groups, Set<String>? matches) {
  if (matches == null) return groups;
  return [
    for (final group in groups)
      if (group.documents.any((document) => matches.contains(document.id)))
        (
          folderId: group.folderId,
          folderName: group.folderName,
          documents: [
            for (final document in group.documents)
              if (matches.contains(document.id)) document,
          ],
        ),
  ];
}

bool titleFits(String title) {
  final trimmed = title.trim();
  return trimmed.isNotEmpty && trimmed.length <= maxDocumentTitle;
}
