import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/documents/data/bridge_document_repository.dart';
import 'package:brick_scan/features/documents/data/file_picker_image_source.dart';
import 'package:brick_scan/features/documents/data/platform_picture_converter.dart';
import 'package:brick_scan/features/documents/domain/document_repository.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/domain/picture_converter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_providers.g.dart';

@Riverpod(keepAlive: true)
DocumentRepository documentRepository(Ref ref) => BridgeDocumentRepository(
  () => ref.read(scanEngineProvider.future),
  pictures: ref.read(pictureConverterProvider),
);

@Riverpod(keepAlive: true)
PictureConverter pictureConverter(Ref ref) => const PlatformPictureConverter();

@Riverpod(keepAlive: true)
PageImageSource pageImageSource(Ref ref) => const FilePickerImageSource();
