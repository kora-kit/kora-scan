import 'dart:math' as math;

import 'package:brick_scan/features/tools/domain/scan_tool.dart';
import 'package:brick_scan/features/tools/presentation/recent_tools.dart';
import 'package:brick_scan/features/tools/presentation/tool_runner.dart';
import 'package:brick_scan/features/tools/presentation/tool_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ToolsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen> {
  bool _searching = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final sections = arrangeTools((tool) => l10n.toolMatches(tool, _query));
    final recent = _searching && _query.trim().isEmpty
        ? ref.watch(recentToolsProvider)
        : const <ScanTool>[];
    return BrickScaffold(
      title: l10n.toolsTitle,
      padded: false,
      actions: [
        if (!_searching)
          BrickIconButton(
            icon: Icons.search_rounded,
            label: l10n.toolsSearch,
            onPressed: () => setState(() => _searching = true),
          ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_searching)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.md),
              child: BrickSearchField(
                hint: l10n.toolsSearch,
                autofocus: true,
                clearLabel: l10n.toolsSearchClear,
                cancelLabel: l10n.libraryCancel,
                onChanged: (text) => setState(() => _query = text),
                onCancel: () => setState(() {
                  _searching = false;
                  _query = '';
                }),
              ),
            ),
          Expanded(
            child: sections.isEmpty
                ? BrickEmptyState(
                    title: l10n.toolsNoMatch,
                    icon: Icons.search_off_rounded,
                    action: BrickButton(
                      label: l10n.toolScanPages,
                      icon: Icons.document_scanner_outlined,
                      onPressed: () =>
                          runScanTool(context, ref, ScanTool.scanPages),
                    ),
                  )
                : SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: spacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (recent.isNotEmpty) ...[
                          BrickSectionHeader(title: l10n.toolsRecent),
                          _ToolTiles(tools: recent, recent: true),
                        ],
                        for (final section in sections) ...[
                          BrickSectionHeader(
                            title: l10n.toolGroupName(section.group),
                          ),
                          _ToolTiles(tools: section.tools),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ToolTiles extends ConsumerWidget {
  const new({required this.tools, this.recent = false});

  final List<ScanTool> tools;
  final bool recent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final widest = MediaQuery.textScalerOf(context)
        .scale(spacing.gridTile - spacing.xl);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = math.max(2, constraints.maxWidth ~/ widest);
          final width = constraints.maxWidth / columns;
          return Wrap(
            children: [
              for (final tool in tools)
                SizedBox(
                  width: width,
                  child: BrickRoundButton(
                    key: ValueKey((tool, recent: recent)),
                    icon: tool.icon,
                    label: l10n.toolName(tool),
                    onPressed: () => runScanTool(context, ref, tool),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
