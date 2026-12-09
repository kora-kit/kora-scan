enum ExportFormat { pdf, images, text, word }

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

enum ExportDestination { share, save, print }

const pdfMimeType = 'application/pdf';

const maxWatermarkCharacters = 60;

const readySizeTargets = [2, 5, 10];

extension ExportFormatFiles on ExportFormat {
  String get extension => switch (this) {
    ExportFormat.pdf => 'pdf',
    ExportFormat.images => '',
    ExportFormat.text => TextFileKind.plain.extension,
    ExportFormat.word => TextFileKind.word.extension,
  };

  bool get needsText => this == ExportFormat.text || this == ExportFormat.word;
}
