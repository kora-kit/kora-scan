import 'package:brick_scan/features/tools/domain/scan_tool.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recent_tools.g.dart';

@Riverpod(keepAlive: true)
class RecentTools extends _$RecentTools {
  @override
  List<ScanTool> build() => const [];

  void opened(ScanTool tool) => state = rememberTool(state, tool);
}
