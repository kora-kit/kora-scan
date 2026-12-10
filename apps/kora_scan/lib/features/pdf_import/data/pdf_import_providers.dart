import 'dart:ui';

import 'package:kora_scan/app/engine_providers.dart';
import 'package:kora_scan/features/export/domain/export_paper.dart';
import 'package:kora_scan/features/pdf_import/data/bridge_pdf_import_repository.dart';
import 'package:kora_scan/features/pdf_import/data/file_picker_pdf_source.dart';
import 'package:kora_scan/features/pdf_import/domain/pdf_import_repository.dart';
import 'package:kora_scan/features/pdf_import/domain/text_file.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pdf_import_providers.g.dart';

@Riverpod(keepAlive: true)
PdfImportRepository pdfImportRepository(Ref ref) => BridgePdfImportRepository(
  () => ref.read(scanEngineProvider.future),
  paper: () =>
      ExportPaper.defaultFor(PlatformDispatcher.instance.locale.countryCode),
);

@Riverpod(keepAlive: true)
PdfFileSource pdfFileSource(Ref ref) => const FilePickerPdfSource();

@Riverpod(keepAlive: true)
PdfFileSource textFileSource(Ref ref) =>
    const FilePickerPdfSource(extensions: textFileExtensions);
