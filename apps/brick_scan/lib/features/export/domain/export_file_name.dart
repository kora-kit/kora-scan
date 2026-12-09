const _fallbackName = 'scan';
const _maxNameLength = 80;
final _unsafe = RegExp(r'[\\/:*?"<>|\x00-\x1F]+');
final _spaces = RegExp(r'\s+');
final _leadingDots = RegExp(r'^\.+');

String exportFileName(String title, String extension) =>
    '${exportBaseName(title)}.$extension';

String exportBaseName(String title) => cleanFileName(title) ?? _fallbackName;

String? cleanFileName(String typed) {
  final cleaned = typed
      .replaceAll(_unsafe, ' ')
      .trim()
      .replaceAll(_leadingDots, '')
      .replaceAll(_spaces, ' ')
      .trim();
  if (cleaned.isEmpty) return null;
  return cleaned.length > _maxNameLength
      ? cleaned.substring(0, _maxNameLength).trimRight()
      : cleaned;
}

String chosenBaseName(String? typed, String title) =>
    (typed == null ? null : cleanFileName(typed)) ?? exportBaseName(title);
