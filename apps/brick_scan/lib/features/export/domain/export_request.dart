import 'package:brick_scan/features/export/domain/export_paper.dart';

enum ImageFileFormat {
  jpeg('jpeg', 'image/jpeg'),
  png('png', 'image/png');

  new(this.code, this.mimeType);

  final String code;
  final String mimeType;
}

sealed class ExportRequest {
  const new();
}

final class PdfExport extends ExportRequest {
  const new(this.paper);

  final ExportPaper paper;
}

final class ImagesExport extends ExportRequest {
  const new(this.format);

  final ImageFileFormat format;
}
