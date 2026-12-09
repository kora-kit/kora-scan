import 'dart:io';

import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class DeviceExportTarget implements ExportTarget {
  const new();

  static const _folder = 'exports';

  @override
  Future<String> reserveFolder() async {
    final base = await getTemporaryDirectory();
    final folder = Directory('${base.path}/$_folder');
    if (folder.existsSync()) await folder.delete(recursive: true);
    final unique = await folder.createTemp();
    return unique.path;
  }

  @override
  Future<void> share(List<String> paths, {required String mimeType}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [for (final path in paths) XFile(path, mimeType: mimeType)],
      ),
    );
  }

  @override
  Future<void> release(String folder) async {
    final directory = Directory(folder);
    if (directory.existsSync()) await directory.delete(recursive: true);
  }
}
