typedef PageRange = ({int first, int last});

typedef SplitPart = ({PageRange range, String title});

const maxDocumentTitle = 80;

String fitTitle(String base, String Function(String base) title) {
  var shortened = base;
  while (true) {
    final candidate = title(shortened);
    if (candidate.length <= maxDocumentTitle || shortened.isEmpty) {
      return candidate;
    }
    shortened = shortened.substring(0, shortened.length - 1).trimRight();
  }
}

enum SplitMode { ranges, pick, each }

const splitEveryPage = 'each';

List<PageRange> eachPageRanges(int pageCount) => [
  for (var page = 1; page <= pageCount; page++) (first: page, last: page),
];

List<PageRange>? groupRanges(Map<int, int> groupOfPage) {
  final byGroup = <int, List<int>>{};
  for (final MapEntry(key: page, value: group) in groupOfPage.entries) {
    byGroup.putIfAbsent(group, () => []).add(page);
  }
  final ranges = <PageRange>[];
  for (final group in byGroup.keys.toList()..sort()) {
    final pages = byGroup[group]!..sort();
    if (pages.last - pages.first + 1 != pages.length) return null;
    ranges.add((first: pages.first, last: pages.last));
  }
  return ranges;
}
