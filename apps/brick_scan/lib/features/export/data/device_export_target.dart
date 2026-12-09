import 'dart:io';
import 'dart:typed_data';

import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class DeviceExportTarget implements ExportTarget {
  const new();

  static const _folder = 'exports';

  @override
  Future<String> reserveFolder() async {
    final base = await getTemporaryDirectory();
    final folder = Directory('${base.path}/$_folder');
    if (!folder.existsSync()) await folder.create(recursive: true);
    final unique = await folder.createTemp();
    return unique.path;
  }

  @override
  Future<ShareOutcome> share(
    List<String> paths, {
    required String mimeType,
  }) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [for (final path in paths) XFile(path, mimeType: mimeType)],
      ),
    );
    return result.status == ShareResultStatus.success
        ? ShareOutcome.sent
        : ShareOutcome.dismissed;
  }

  @override
  Future<SaveOutcome> save(
    List<String> paths, {
    required String mimeType,
  }) async {
    var total = 0;
    try {
      for (final path in paths) {
        final bytes = await File(path).readAsBytes();
        final saved = await FilePicker.saveFile(
          fileName: _name(path),
          bytes: bytes,
          mimeType: mimeType,
        );
        if (saved == null) {
          return total == 0 ? const SaveDismissed() : SavedFiles(total);
        }
        total += bytes.length;
      }
      return SavedFiles(total);
    } on FileSystemException {
      return const SaveRefused();
    }
  }

  String _name(String path) => path.split(Platform.pathSeparator).last;

  @override
  Future<Uint8List> read(String path) => File(path).readAsBytes();

  @override
  Future<void> release(String folder) async {
    final directory = Directory(folder);
    if (directory.existsSync()) await directory.delete(recursive: true);
  }
}
