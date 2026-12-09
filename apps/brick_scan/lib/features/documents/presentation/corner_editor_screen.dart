import 'dart:async';

import 'package:brick_scan/app/accent.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/presentation/corner_canvas.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_bar.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/editing/presentation/discard_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CornerEditorScreen extends ConsumerStatefulWidget {
  const new({
    required this.documentId,
    required this.pageId,
    this.back = false,
    super.key,
  });

  final String documentId;
  final String pageId;
  final bool back;

  @override
  ConsumerState<CornerEditorScreen> createState() => _CornerEditorScreenState();
}

class _CornerEditorScreenState extends ConsumerState<CornerEditorScreen> {
  DocumentFailure? _failure;
  bool _saving = false;
  bool _leaving = false;

  CornerEditorControllerProvider get _provider =>
      cornerEditorControllerProvider(
        widget.documentId,
        widget.pageId,
        widget.back,
      );

  void _leave() {
    setState(() => _leaving = true);
    context.pop();
  }

  Future<void> _confirm() async {
    setState(() => _saving = true);
    final controller = ref.read(_provider.notifier);
    final dropsTrim = controller.dropsTrim();
    final failure = await controller.confirm();
    if (!mounted) return;
    if (failure == null) {
      if (dropsTrim) {
        BrickToast.show(
          context,
          message: AppLocalizations.of(context).trimRemovedNotice,
          icon: Icons.info_outline,
        );
      }
      return _leave();
    }
    setState(() {
      _failure = failure;
      _saving = false;
    });
  }

  Future<void> _cancel(CornerEditorState editor) async {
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
        await _confirm();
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
          title: widget.back
              ? l10n.pageAdjustBackCorners
              : l10n.pageAdjustCorners,
          subtitle: loaded == null
              ? null
              : l10n.reviewPageOf(loaded.page.position + 1, loaded.pageCount),
          actions: [
            BrickIconButton(
              icon: Icons.undo_rounded,
              label: l10n.editingUndo,
              onPressed: (loaded?.undo.isEmpty ?? true)
                  ? null
                  : controller.undo,
            ),
            BrickIconButton(
              icon: Icons.redo_rounded,
              label: l10n.editingRedo,
              onPressed: (loaded?.redo.isEmpty ?? true)
                  ? null
                  : controller.redo,
            ),
            BrickButton(
              label: l10n.cornerConfirm,
              size: BrickButtonSize.small,
              loading: _saving,
              onPressed: loaded == null || loaded.problem != null
                  ? null
                  : _confirm,
            ),
          ],
          banner: _Banner(failure: _failure, editor: loaded),
          body: BrickAsyncView<CornerEditorState>(
            state: switch (editor) {
              AsyncData(value: Ok(:final value)) => BrickLoaded(value),
              AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
              AsyncError() => const BrickLoadFailed(DocumentUnexpected('app')),
              AsyncLoading() => const BrickLoading(),
            },
            isEmpty: (_) => false,
            data: (_, value) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: RotatedBox(
                    quarterTurns: value.quarterTurns,
                    child: CornerCanvas.forEditor(
                      editor: value,
                      controller: controller,
                    ),
                  ),
                ),
                CornerEditorBar(editor: value, controller: controller),
              ],
            ),
            empty: (_) => const SizedBox.shrink(),
            error: (_, failure) => BrickEmptyState(
              icon: Icons.error_outline,
              title: l10n.documentFailure(
                failure is DocumentFailure
                    ? failure
                    : const DocumentUnexpected('app'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const new({required this.failure, required this.editor});

  final DocumentFailure? failure;
  final CornerEditorState? editor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = this.failure;
    final problem = editor?.problem;
    if (failure != null) {
      return BrickStatusBanner(
        message: l10n.documentFailure(failure),
        tone: BrickTone.danger,
        icon: Icons.error_outline,
      );
    }
    if (problem != null) {
      return Semantics(
        liveRegion: true,
        child: BrickStatusBanner(
          message: l10n.cornerProblem(problem),
          tone: BrickTone.warning,
          icon: Icons.warning_amber_outlined,
        ),
      );
    }
    if ((editor?.page.erased ?? false) && !(editor?.back ?? false)) {
      return BrickStatusBanner(
        message: l10n.cornersErasedNote,
        icon: Icons.auto_fix_high_outlined,
      );
    }
    return const SizedBox.shrink();
  }
}

extension on AppLocalizations {
  String cornerProblem(CornerProblem problem) => switch (problem) {
    CornerProblem.outsideImage => cornerProblemOutside,
    CornerProblem.notConvex => cornerProblemNotConvex,
    CornerProblem.tooSmall => cornerProblemTooSmall,
  };
}
