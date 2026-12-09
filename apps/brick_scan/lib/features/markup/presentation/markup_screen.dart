import 'package:brick_scan/features/markup/domain/markup_failure.dart';
import 'package:brick_scan/features/markup/presentation/markings_sheet.dart';
import 'package:brick_scan/features/markup/presentation/markup_canvas.dart';
import 'package:brick_scan/features/markup/presentation/markup_controller.dart';
import 'package:brick_scan/features/markup/presentation/markup_text.dart';
import 'package:brick_scan/features/markup/presentation/markup_toolbar.dart';
import 'package:brick_scan/features/markup/presentation/note_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class MarkupScreen extends ConsumerWidget {
  const new({required this.pageId, super.key});

  final String pageId;

  Future<void> _list(BuildContext context, WidgetRef ref) async {
    final provider = markupControllerProvider(pageId);
    final controller = ref.read(provider.notifier);
    final choice = await MarkingsSheet.show(
      context,
      ref.read(provider).markings,
    );
    if (!context.mounted) return;
    switch (choice) {
      case MarkingChosen(:final id):
        controller
          ..setHidden(hidden: false)
          ..useTool(MarkTool.move)
          ..select(id);
      case NoteAtCentre():
        final answer = await NoteSheet.show(context);
        final text = answer?.text;
        if (text == null) return;
        controller.setHidden(hidden: false);
        await controller.addNote((x: 0.5, y: 0.5), text);
      case null:
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final markup = ref.watch(markupControllerProvider(pageId));
    final page = markup.page;
    final failure = markup.failure;
    final hint = markup.hidden
        ? l10n.markupHintHidden
        : switch (markup.tool) {
            MarkTool.highlight || MarkTool.pen => l10n.markupHintDraw,
            MarkTool.note => l10n.markupHintNote,
            MarkTool.move => l10n.markupHintMove,
            MarkTool.remove => l10n.markupHintRemove,
          };
    return BrickScaffold(
      title: l10n.markupTitle,
      actions: [
        if (page != null)
          BrickButton(
            label: l10n.markupList,
            icon: Icons.list_alt_outlined,
            variant: BrickButtonVariant.quiet,
            onPressed: () => _list(context, ref),
          ),
      ],
      body: !markup.ready
          ? Center(child: BrickProgress(label: l10n.markupLoading))
          : page == null
          ? BrickEmptyState(
              icon: Icons.error_outline,
              title: l10n.markupFailure(
                failure ?? const MarkupPageUnreadable(),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrickStatusBanner(
                  message: failure == null ? hint : l10n.markupFailure(failure),
                  tone: failure == null ? BrickTone.neutral : BrickTone.danger,
                  icon: failure == null
                      ? Icons.info_outline
                      : Icons.error_outline,
                ),
                Expanded(
                  flex: 3,
                  child: MarkupCanvas(pageId: pageId, page: page),
                ),
                Flexible(
                  flex: 2,
                  child: SingleChildScrollView(
                    child: MarkupToolbar(pageId: pageId),
                  ),
                ),
              ],
            ),
    );
  }
}
