const _fallbackName = 'scan';
const _maxNameLength = 80;
final _unsafe = RegExp(r'[\\/:*?"<>|\x00-\x1F]+');
final _spaces = RegExp(r'\s+');
final _leadingDots = RegExp(r'^\.+');

String exportFileName(String title, String extension) =>
    '${exportBaseName(title)}.$extension';

String exportBaseName(String title) {
  final cleaned = title
      .replaceAll(_unsafe, ' ')
      .trim()
      .replaceAll(_leadingDots, '')
      .replaceAll(_spaces, ' ')
      .trim();
  final name = cleaned.isEmpty ? _fallbackName : cleaned;
  final short = name.length > _maxNameLength
      ? name.substring(0, _maxNameLength).trimRight()
      : name;
  return short;
}
