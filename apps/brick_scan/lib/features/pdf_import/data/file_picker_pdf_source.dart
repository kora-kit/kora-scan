import 'package:brick_scan/features/pdf_import/domain/pdf_import_repository.dart';
import 'package:file_picker/file_picker.dart';

class FilePickerPdfSource implements PdfFileSource {
  const new({this.extensions = const ['pdf']});

  final List<String> extensions;

  @override
  Future<List<PickedPdf>> pickPdfs() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    return [
      for (final file in files)
        if (file.path case final String path) (path: path, name: file.name),
    ];
  }

  @override
  Future<void> discardPicked() => FilePicker.clearTemporaryFiles();
}
