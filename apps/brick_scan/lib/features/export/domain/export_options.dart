import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'export_options.freezed.dart';

@freezed
abstract class ExportOptions with _$ExportOptions {
  const factory({
    @Default(ExportFormat.pdf) ExportFormat format,
    ExportPaper? paper,
    String? fileName,
    int? targetBytes,
    @Default(true) bool textLayer,
    @Default(true) bool markings,
    List<String>? pageIds,
    @Default(ImageFileFormat.jpeg) ImageFileFormat imageFormat,
    @Default(false) bool wordPictures,
    String? password,
    String? watermark,
    @Default(false) bool exportWhatIsReady,
  }) = _ExportOptions;
}

@freezed
abstract class ExportSeed with _$ExportSeed {
  const factory({
    required List<String> documentIds,
    @Default(ExportFormat.pdf) ExportFormat format,
    ExportPaper? paper,
    List<String>? pageIds,
  }) = _ExportSeed;
}

typedef ExportRemembered = ({ExportFormat format, ExportPaper? paper});

abstract interface class ExportPreferences {
  Future<ExportRemembered?> read();

  Future<void> write(ExportFormat format, ExportPaper? paper);
}
