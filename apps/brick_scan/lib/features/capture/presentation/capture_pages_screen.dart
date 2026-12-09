import 'dart:async';

import 'package:brick_scan/app/accent.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_page_picture.dart';
import 'package:brick_scan/features/capture/presentation/capture_text.dart';
import 'package:brick_scan/features/capture/presentation/capture_tray_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CapturePagesScreen extends ConsumerStatefulWidget {
  const new({
    required this.folderId,
    required this.documentId,
    required this.initialItem,
    super.key,
  });

  final String? folderId;
  final String? documentId;
  final int initialItem;

  @override
  ConsumerState<CapturePagesScreen> createState() => _CapturePagesState();
}

class _CapturePagesState extends ConsumerState<CapturePagesScreen> {
  late int _index = widget.initialItem < 0 ? 0 : widget.initialItem;
  late final PageController _pager = PageController(initialPage: _index);

  CaptureTarget get _target =>
      (folderId: widget.folderId, documentId: widget.documentId);

  CaptureController get _controller =>
      ref.read(captureControllerProvider(_target).notifier);

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  void _show(int index) {
    setState(() => _index = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pager.hasClients) _pager.jumpToPage(index);
    });
  }

  Future<void> _undo(int? index) async {
    await _controller.undoRemove();
    if (index != null && mounted) _show(index);
  }

  Future<void> _allPages() async {
    final chosen = await showCaptureTray(context, _target);
    if (chosen != null && mounted) _show(chosen);
  }

  Future<void> _move(int from, int to) async {
    await _controller.move(from, to);
    if (mounted) _show(to);
  }

  Future<void> _adjust(String fileId) => context.push<void>(
    AppRoutes.captureCornersLocation(
      widget.folderId,
      documentId: widget.documentId,
      fileId: fileId,
    ),
  );

  Future<void> _retake(int index) async {
    await _controller.retake(index);
    if (mounted) context.pop();
  }

  Future<void> _delete(int index) async {
    final emptied = await _controller.remove(index);
    if (!emptied || !mounted) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        AppLocalizations.of(context).captureTrayNoPages,
        Directionality.of(context),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final capture = ref.watch(captureControllerProvider(_target));
    final items = capture.items;
    final index = items.isEmpty ? 0 : _index.clamp(0, items.length - 1);
    final item = items.elementAtOrNull(index);
    return BrickDarkZone(
      accent: scanAccent,
      child: BrickScaffold(
        immersive: true,
        padded: false,
        title: item == null
            ? l10n.captureTrayTitle
            : l10n.reviewPageOf(index + 1, items.length),
        actions: [
          BrickIconButton(
            icon: Icons.arrow_back_rounded,
            label: l10n.captureMoveEarlier,
            onPressed: index > 0
                ? () => unawaited(_move(index, index - 1))
                : null,
          ),
          BrickIconButton(
            icon: Icons.arrow_forward_rounded,
            label: l10n.captureMoveLater,
            onPressed: index < items.length - 1
                ? () => unawaited(_move(index, index + 1))
                : null,
          ),
          BrickIconButton(
            icon: Icons.grid_view_rounded,
            label: l10n.capturePagesAll,
            onPressed: () => unawaited(_allPages()),
          ),
        ],
        banner: _PagesBanner(
          capture: capture,
          onUndo: () => unawaited(_undo(capture.removed?.index)),
        ),
        body: item == null
            ? BrickEmptyState(
                icon: Icons.photo_library_outlined,
                title: l10n.captureTrayEmpty,
                message: l10n.captureTrayEmptyMessage,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: PageView.builder(
                      controller: _pager,
                      itemCount: items.length,
                      onPageChanged: (page) => setState(() => _index = page),
                      itemBuilder: (context, page) => CapturePagePicture(
                        key: ValueKey(items[page].page.fileId),
                        item: items[page],
                        number: page + 1,
                      ),
                    ),
                  ),
                  _PageActions(
                    onAdjust: switch (item) {
                      PendingItem(:final page) => () => unawaited(
                        _adjust(page.fileId),
                      ),
                      MadeItem() => null,
                    },
                    onRetake: () => unawaited(_retake(index)),
                    onDelete: () => unawaited(_delete(index)),
                  ),
                ],
              ),
      ),
    );
  }
}

class _PagesBanner extends StatelessWidget {
  const new({required this.capture, required this.onUndo});

  final CaptureState capture;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = capture.failure;
    if (failure != null) {
      return BrickStatusBanner(
        message: l10n.captureFailure(failure),
        tone: BrickTone.danger,
        icon: Icons.error_outline,
      );
    }
    if (capture.removed != null) {
      return BrickStatusBanner(
        message: l10n.captureRemoved,
        action: BrickButton(
          label: l10n.captureUndoRemove,
          icon: Icons.undo_rounded,
          variant: BrickButtonVariant.outline,
          size: BrickButtonSize.small,
          onPressed: onUndo,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _PageActions extends StatelessWidget {
  const new({
    required this.onAdjust,
    required this.onRetake,
    required this.onDelete,
  });

  final VoidCallback? onAdjust;
  final VoidCallback onRetake;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.md),
      child: Wrap(
        spacing: spacing.lg,
        runSpacing: spacing.sm,
        alignment: WrapAlignment.center,
        children: [
          BrickRoundButton(
            icon: Icons.crop_rounded,
            label: l10n.pageAdjustCorners,
            tone: BrickRoundTone.accent,
            onPressed: onAdjust,
          ),
          BrickRoundButton(
            icon: Icons.replay_rounded,
            label: l10n.captureRetake,
            onPressed: onRetake,
          ),
          BrickRoundButton(
            icon: Icons.delete_outline_rounded,
            label: l10n.captureDeletePage,
            tone: BrickRoundTone.danger,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
