import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:file_picker/file_picker.dart';

class FilePickerImageSource implements PageImageSource {
  const new();

  static const _extensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'bmp',
    'tif',
    'tiff',
    'heic',
    'heif',
  ];

  @override
  Future<PickedImages> pickImages() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: _extensions,
    );
    final paths = [
      for (final file in files)
        if (file.path case final String path) path,
    ];
    return paths.isEmpty ? const ImagesNotChosen() : ImagesChosen(paths);
  }

  @override
  Future<void> discardPicked() => FilePicker.clearTemporaryFiles();
}
