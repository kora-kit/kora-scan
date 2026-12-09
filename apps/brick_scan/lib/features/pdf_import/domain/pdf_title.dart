const maxPdfTitleLength = 80;
const _extension = '.pdf';

String pdfTitle(String fileName, String fallback) {
  final name = fileName.toLowerCase().endsWith(_extension)
      ? fileName.substring(0, fileName.length - _extension.length)
      : fileName;
  final trimmed = name.trim();
  if (trimmed.isEmpty) return fallback;
  final characters = trimmed.runes.toList();
  if (characters.length <= maxPdfTitleLength) return trimmed;
  return String.fromCharCodes(characters.take(maxPdfTitleLength)).trimRight();
}
