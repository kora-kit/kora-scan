import 'dart:io';

import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class DeviceExportTarget implements ExportTarget {
  const new();

  static const _folder = 'exports';

  @override
  Future<String> reserve(String fileName) async {
    final base = await getTemporaryDirectory();
    final folder = Directory('${base.path}/$_folder');
    if (folder.existsSync()) await folder.delete(recursive: true);
    final unique = await Directory(
      '${folder.path}/${DateTime.now().microsecondsSinceEpoch}',
    ).create(recursive: true);
    return '${unique.path}/$fileName';
  }

  @override
  Future<void> share(String path, {required String mimeType}) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(path, mimeType: mimeType)]),
    );
  }

  @override
  Future<void> release(String path) async {
    final folder = File(path).parent;
    if (folder.existsSync()) await folder.delete(recursive: true);
  }
}
