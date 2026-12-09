import 'package:brick_scan/features/pdf_import/domain/text_file.dart';

const maxPdfTitleLength = 80;
const List<String> _extensions = ['pdf', ...textFileExtensions];

String pdfTitle(String fileName, String fallback) {
  final extension = fileExtension(fileName);
  final name = extension != null && _extensions.contains(extension)
      ? fileName.substring(0, fileName.length - extension.length - 1)
      : fileName;
  final trimmed = name.trim();
  if (trimmed.isEmpty) return fallback;
  final characters = trimmed.runes.toList();
  if (characters.length <= maxPdfTitleLength) return trimmed;
  return String.fromCharCodes(characters.take(maxPdfTitleLength)).trimRight();
}
