import 'package:brick_scan/features/export/domain/export_options.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'export_options_controller.g.dart';

@riverpod
class ExportOptionsController extends _$ExportOptionsController {
  @override
  ExportOptions build(ExportSeed seed) => ExportOptions(
    format: seed.format,
    paper: seed.paper,
    pageIds: seed.pageIds,
  );

  void update(ExportOptions Function(ExportOptions options) change) =>
      state = change(state);
}
