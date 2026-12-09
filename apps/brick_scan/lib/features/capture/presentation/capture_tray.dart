import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_preview.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _TrayAction { retake, remove }

class CaptureTray extends ConsumerWidget {
  const new({required this.folderId, required this.pages, super.key});

  final String? folderId;
  final List<CapturedPage> pages;

  Future<void> _open(BuildContext context, WidgetRef ref, int index) async {
    final l10n = AppLocalizations.of(context);
    final action = await BrickActionSheet.show<_TrayAction>(
      context: context,
      title: l10n.pageLabel(index + 1),
      actions: [
        BrickSheetAction(
          value: _TrayAction.retake,
          label: l10n.captureRetake,
          icon: Icons.replay,
        ),
        BrickSheetAction(
          value: _TrayAction.remove,
          label: l10n.captureRemove,
          icon: Icons.delete_outline,
          destructive: true,
        ),
      ],
    );
    final controller = ref.read(captureControllerProvider(folderId).notifier);
    switch (action) {
      case _TrayAction.retake:
        controller.retake(index);
      case _TrayAction.remove:
        await controller.remove(index);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.brick.spacing;
    return SizedBox(
      height: spacing.gridTile,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: pages.length,
        separatorBuilder: (_, _) => SizedBox(width: spacing.sm),
        itemBuilder: (context, index) => _TrayTile(
          key: ValueKey(pages[index].fileId),
          page: pages[index],
          number: index + 1,
          onOpen: () => _open(context, ref, index),
        ),
      ),
    );
  }
}

class _TrayTile extends ConsumerWidget {
  const new({
    required this.page,
    required this.number,
    required this.onOpen,
    super.key,
  });

  final CapturedPage page;
  final int number;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = AppLocalizations.of(context).pageLabel(number);
    final preview = ref.watch(capturePreviewProvider(page.fileId));
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onOpen,
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: BrickMediaTile(
            placeholderIcon: Icons.description_outlined,
            image: switch (preview) {
              AsyncData(value: Ok(:final value)) => MemoryImage(value),
              _ => null,
            },
            caption: label,
          ),
        ),
      ),
    );
  }
}
