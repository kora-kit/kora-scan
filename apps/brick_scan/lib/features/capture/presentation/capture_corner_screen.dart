import 'dart:async';

import 'package:brick_scan/app/accent.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_corner_editor.dart';
import 'package:brick_scan/features/capture/presentation/capture_text.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/presentation/corner_canvas.dart';
import 'package:brick_scan/features/editing/presentation/discard_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CaptureCornerScreen extends ConsumerStatefulWidget {
  const new({
    required this.folderId,
    required this.documentId,
    required this.fileId,
    super.key,
  });

  final String? folderId;
  final String? documentId;
  final String fileId;

  @override
  ConsumerState<CaptureCornerScreen> createState() => _CaptureCornerState();
}

class _CaptureCornerState extends ConsumerState<CaptureCornerScreen> {
  CaptureFailure? _failure;
  bool _saving = false;
  bool _leaving = false;

  CaptureCornerEditorProvider get _provider =>
      captureCornerEditorProvider(widget.fileId);

  void _leave() {
    setState(() => _leaving = true);
    context.pop();
  }

  Future<void> _save(CaptureCornerState editor) async {
    if (!editor.changed) return _leave();
    setState(() => _saving = true);
    final target = (folderId: widget.folderId, documentId: widget.documentId);
    final failure = await ref
        .read(captureControllerProvider(target).notifier)
        .setCorners(widget.fileId, editor.corners);
    if (!mounted) return;
    if (failure == null) return _leave();
    setState(() {
      _failure = failure;
      _saving = false;
    });
  }

  Future<void> _cancel(CaptureCornerState editor) async {
    final choice = await DiscardSheet.showTool(
      context,
      canSave: editor.problem == null,
    );
    if (!mounted) return;
    switch (choice) {
      case DiscardChoice.keepEditing:
        return;
      case DiscardChoice.discard:
        _leave();
      case DiscardChoice.save:
        await _save(editor);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final editor = ref.watch(_provider);
    final loaded = switch (editor) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    final controller = ref.read(_provider.notifier);
    return PopScope(
      canPop: _leaving || !(loaded?.changed ?? false),
      onPopInvokedWithResult: (popped, _) {
        if (!popped && loaded != null) unawaited(_cancel(loaded));
      },
      child: BrickDarkZone(
        accent: scanAccent,
        child: BrickScaffold(
          immersive: true,
          title: l10n.pageAdjustCorners,
          actions: [
            BrickButton(
              label: l10n.captureCornersSave,
              size: BrickButtonSize.small,
              loading: _saving,
              onPressed: loaded == null || loaded.problem != null
                  ? null
                  : () => unawaited(_save(loaded)),
            ),
          ],
          banner: _CornerBanner(failure: _failure, editor: loaded),
          body: BrickAsyncView<CaptureCornerState>(
            state: switch (editor) {
              AsyncData(value: Ok(:final value)) => BrickLoaded(value),
              AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
              AsyncError() => const BrickLoadFailed(CaptureUnexpected('app')),
              AsyncLoading() => const BrickLoading(),
            },
            isEmpty: (_) => false,
            data: (_, value) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: CornerCanvas(
                    image: value.photo,
                    imageSize: Size(
                      value.page.width.toDouble(),
                      value.page.height.toDouble(),
                    ),
                    corners: value.corners,
                    selected: value.selected,
                    onBegin: () {},
                    onMoveCorner: controller.moveCorner,
                    onMoveEdge: controller.moveEdge,
                    onSelect: controller.select,
                    onNudge: controller.nudge,
                  ),
                ),
                _CornerTools(editor: value, controller: controller),
              ],
            ),
            empty: (_) => const SizedBox.shrink(),
            error: (_, failure) => BrickEmptyState(
              icon: Icons.error_outline,
              title: l10n.captureFailure(
                failure is CaptureFailure
                    ? failure
                    : const CaptureUnexpected('app'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerBanner extends StatelessWidget {
  const new({required this.failure, required this.editor});

  final CaptureFailure? failure;
  final CaptureCornerState? editor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = this.failure;
    final problem = editor?.problem;
    if (failure != null) {
      return BrickStatusBanner(
        message: l10n.captureFailure(failure),
        tone: BrickTone.danger,
        icon: Icons.error_outline,
      );
    }
    if (problem != null) {
      return Semantics(
        liveRegion: true,
        child: BrickStatusBanner(
          message: switch (problem) {
            CornerProblem.outsideImage => l10n.cornerProblemOutside,
            CornerProblem.notConvex => l10n.cornerProblemNotConvex,
            CornerProblem.tooSmall => l10n.cornerProblemTooSmall,
          },
          tone: BrickTone.warning,
          icon: Icons.warning_amber_outlined,
        ),
      );
    }
    if (editor?.noEdges ?? false) {
      return Semantics(
        liveRegion: true,
        child: BrickStatusBanner(
          message: l10n.captureCornersNoEdges,
          icon: Icons.info_outline,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _CornerTools extends StatelessWidget {
  const new({required this.editor, required this.controller});

  final CaptureCornerState editor;
  final CaptureCornerEditor controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return Padding(
      padding: EdgeInsets.all(tokens.spacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.captureCornersHint,
            textAlign: TextAlign.center,
            style: tokens.typography.footnote.copyWith(
              color: tokens.colors.muted,
            ),
          ),
          SizedBox(height: tokens.spacing.sm),
          Wrap(
            spacing: tokens.spacing.lg,
            runSpacing: tokens.spacing.sm,
            alignment: WrapAlignment.center,
            children: [
              BrickRoundButton(
                icon: Icons.auto_fix_high_outlined,
                label: l10n.captureCornersFindAgain,
                onPressed: editor.searching
                    ? null
                    : () => unawaited(controller.findEdgesAgain()),
              ),
              BrickRoundButton(
                icon: Icons.crop_free_rounded,
                label: l10n.captureCornersWhole,
                onPressed: editor.whole ? null : controller.useWholePhoto,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
