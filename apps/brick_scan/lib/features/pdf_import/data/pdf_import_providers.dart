import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/pdf_import/data/bridge_pdf_import_repository.dart';
import 'package:brick_scan/features/pdf_import/data/file_picker_pdf_source.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_import_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pdf_import_providers.g.dart';

@Riverpod(keepAlive: true)
PdfImportRepository pdfImportRepository(Ref ref) =>
    BridgePdfImportRepository(() => ref.read(scanEngineProvider.future));

@Riverpod(keepAlive: true)
PdfFileSource pdfFileSource(Ref ref) => const FilePickerPdfSource();
