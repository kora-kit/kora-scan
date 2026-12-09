import 'package:brick_scan/features/export/domain/export_options.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesExportStore implements ExportPreferences {
  const new();

  static const _formatKey = 'scan.export.format';
  static const _paperKey = 'scan.export.paper';

  @override
  Future<ExportRemembered?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final format = ExportFormat.values
        .asNameMap()[preferences.getString(_formatKey)];
    if (format == null) return null;
    final paper = ExportPaper.values
        .asNameMap()[preferences.getString(_paperKey)];
    return (format: format, paper: paper);
  }

  @override
  Future<void> write(ExportFormat format, ExportPaper? paper) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_formatKey, format.name);
    if (paper != null) await preferences.setString(_paperKey, paper.name);
  }
}

class MemoryExportStore implements ExportPreferences {
  new([this.remembered]);

  ExportRemembered? remembered;

  @override
  Future<ExportRemembered?> read() async => remembered;

  @override
  Future<void> write(ExportFormat format, ExportPaper? paper) async =>
      remembered = (format: format, paper: paper ?? remembered?.paper);
}
