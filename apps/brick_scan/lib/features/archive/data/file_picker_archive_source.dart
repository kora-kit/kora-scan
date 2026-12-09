import 'package:brick_scan/features/archive/domain/archive_file_source.dart';
import 'package:file_picker/file_picker.dart';

class FilePickerArchiveSource implements ArchiveFileSource {
  const new();

  @override
  Future<String?> pickArchive() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    for (final file in files) {
      if (file.path case final String path) return path;
    }
    return null;
  }

  @override
  Future<void> discardPicked() => FilePicker.clearTemporaryFiles();
}
