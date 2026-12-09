import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/combine/presentation/split_controller.dart';
import 'package:brick_scan/features/combine/presentation/split_pick_grid.dart';
import 'package:brick_scan/features/combine/presentation/split_results.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SplitBody extends ConsumerWidget {
  const new({required this.detail, required this.picked, super.key});

  final DocumentDetail detail;
  final String picked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final provider = splitControllerProvider(detail.document.id, picked);
    final split = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final pageCount = detail.pages.length;
    final ranges = controller.ranges(pageCount);
    final parts = ranges == null
        ? const <SplitPart>[]
        : titledParts(ranges, detail.document.title, l10n);
    final tooMany = parts.length > pageCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.page,
              vertical: spacing.sm,
            ),
            children: [
              BrickSegmentedChoice<SplitMode>(
                segments: [
                  BrickSegment(
                    value: SplitMode.ranges,
                    label: l10n.exportSplitModeRanges,
                    icon: Icons.keyboard_outlined,
                  ),
                  BrickSegment(
                    value: SplitMode.pick,
                    label: l10n.exportSplitModePick,
                    icon: Icons.touch_app_outlined,
                  ),
                  if (pageCount > 1)
                    BrickSegment(
                      value: SplitMode.each,
                      label: l10n.exportSplitModeEach,
                      icon: Icons.view_agenda_outlined,
                    ),
                ],
                selected: split.mode,
                onChanged: controller.setMode,
              ),
              SizedBox(height: spacing.md),
              switch (split.mode) {
                SplitMode.ranges => _RangesField(
                  text: split.rangesText,
                  invalid: split.typedInvalid,
                  pageCount: pageCount,
                  onChanged: (text) => controller.setRanges(text, pageCount),
                ),
                SplitMode.pick => SplitPickGrid(
                  pages: detail.pages,
                  title: detail.document.title,
                  split: split,
                  onToggle: controller.togglePage,
                  onMark: controller.markPage,
                  onNewGroup: controller.newGroup,
                ),
                SplitMode.each => BrickStatusBanner(
                  message: l10n.exportSplitEachNote(pageCount),
                ),
              },
              SizedBox(height: spacing.lg),
              SplitResults(
                parts: parts,
                pages: detail.pages,
                unordered: ranges == null && split.mode == SplitMode.pick,
              ),
            ],
          ),
        ),
        _SplitBar(
          count: parts.length,
          tooMany: tooMany,
          onSplit: parts.isEmpty || tooMany
              ? null
              : () => controller.split(parts),
        ),
      ],
    );
  }
}

class _RangesField extends StatefulWidget {
  const new({
    required this.text,
    required this.invalid,
    required this.pageCount,
    required this.onChanged,
  });

  final String text;
  final bool invalid;
  final int pageCount;
  final ValueChanged<String> onChanged;

  @override
  State<_RangesField> createState() => _RangesFieldState();
}

class _RangesFieldState extends State<_RangesField> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickInput(
      label: l10n.exportSplitRangesLabel,
      hint: l10n.splitRangesHint(widget.pageCount),
      controller: _controller,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
      errorText: widget.invalid
          ? l10n.exportSplitRangesInvalid(widget.pageCount)
          : null,
      onChanged: widget.onChanged,
    );
  }
}

class _SplitBar extends StatelessWidget {
  const new({required this.count, required this.tooMany, this.onSplit});

  final int count;
  final bool tooMany;
  final VoidCallback? onSplit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.spacing.page,
          tokens.spacing.sm,
          tokens.spacing.page,
          tokens.spacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tooMany ? l10n.exportSplitTooMany : l10n.exportSplitKeepNote,
              textAlign: TextAlign.center,
              style: tokens.typography.footnote.copyWith(
                color: tooMany ? tokens.colors.danger : tokens.colors.muted,
              ),
            ),
            SizedBox(height: tokens.spacing.sm),
            BrickButton(
              label: l10n.exportSplitAction(count),
              icon: Icons.call_split_rounded,
              expand: true,
              onPressed: onSplit,
            ),
          ],
        ),
      ),
    );
  }
}
