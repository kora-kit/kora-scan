typedef PageRange = ({int first, int last});

typedef SplitPart = ({PageRange range, String title});

typedef PartTitle = String Function(String base, int number);

const maxDocumentTitle = 80;

List<SplitPart> splitParts(
  List<PageRange> ranges,
  String base,
  PartTitle title,
) => [
  for (final (index, range) in ranges.indexed)
    (range: range, title: fitTitle(base, (b) => title(b, index + 1))),
];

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
