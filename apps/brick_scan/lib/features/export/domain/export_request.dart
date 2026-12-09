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
  const new(this.paper, {this.targetBytes, this.password, this.watermark});

  static const maxWatermarkCharacters = 60;

  final ExportPaper paper;
  final int? targetBytes;
  final String? password;
  final String? watermark;
}

final class ImagesExport extends ExportRequest {
  const new(this.format);

  final ImageFileFormat format;
}
