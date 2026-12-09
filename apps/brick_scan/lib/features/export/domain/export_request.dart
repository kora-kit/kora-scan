import 'package:brick_scan/features/export/domain/export_paper.dart';

enum ImageFileFormat {
  jpeg('jpeg', 'image/jpeg'),
  png('png', 'image/png');

  new(this.code, this.mimeType);

  final String code;
  final String mimeType;
}

enum TextFileKind {
  plain('txt', 'text/plain'),
  word(
    'docx',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  );

  new(this.extension, this.mimeType);

  final String extension;
  final String mimeType;
}

sealed class ExportRequest {
  const new();
}

final class PdfExport extends ExportRequest {
  const new(
    this.paper, {
    this.targetBytes,
    this.password,
    this.watermark,
    this.markings = true,
  });

  static const maxWatermarkCharacters = 60;

  final ExportPaper paper;
  final int? targetBytes;
  final String? password;
  final String? watermark;
  final bool markings;
}

final class ImagesExport extends ExportRequest {
  const new(this.format);

  final ImageFileFormat format;
}

final class TextExport extends ExportRequest {
  const new(this.kind, {required this.pageMarker, this.withImages = false});

  final TextFileKind kind;
  final String pageMarker;
  final bool withImages;
}
