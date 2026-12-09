import 'dart:async';

import 'package:brick_scan/app/accent.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/editing/presentation/discard_sheet.dart';
import 'package:brick_scan/features/editing/presentation/trim_canvas.dart';
import 'package:brick_scan/features/editing/presentation/trim_editor_bar.dart';
import 'package:brick_scan/features/editing/presentation/trim_editor_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class TrimEditorScreen extends ConsumerStatefulWidget {
  const new({required this.documentId, required this.pageId, super.key});

  final String documentId;
  final String pageId;

  @override
  ConsumerState<TrimEditorScreen> createState() => _TrimEditorScreenState();
}

class _TrimEditorScreenState extends ConsumerState<TrimEditorScreen> {
  DocumentFailure? _failure;
  bool _saving = false;
  bool _leaving = false;

  TrimEditorControllerProvider get _provider =>
      trimEditorControllerProvider(widget.documentId, widget.pageId);

  void _leave() {
    setState(() => _leaving = true);
    context.pop();
  }

  Future<void> _confirm() async {
    setState(() => _saving = true);
    final failure = await ref.read(_provider.notifier).confirm();
    if (!mounted) return;
    if (failure == null) return _leave();
    setState(() {
      _failure = failure;
      _saving = false;
    });
  }

  Future<void> _cancel(TrimEditorState editor) async {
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
          title: l10n.editingTrim,
          subtitle: loaded == null
              ? null
              : l10n.reviewPageOf(loaded.page.position + 1, loaded.pageCount),
          actions: [
            BrickButton(
              label: l10n.trimApply,
              size: BrickButtonSize.small,
              loading: _saving,
              onPressed: loaded == null || loaded.problem != null
                  ? null
                  : _confirm,
            ),
          ],
          banner: _Banner(failure: _failure, editor: loaded),
          body: BrickAsyncView<TrimEditorState>(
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
                  child: TrimCanvas(editor: value, controller: controller),
                ),
                TrimEditorBar(editor: value, controller: controller),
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
  final TrimEditorState? editor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = this.failure;
    if (failure != null) {
      return BrickStatusBanner(
        message: l10n.documentFailure(failure),
        tone: BrickTone.danger,
        icon: Icons.error_outline,
      );
    }
    if (editor?.problem != null) {
      return Semantics(
        liveRegion: true,
        child: BrickStatusBanner(
          message: l10n.trimTooSmall,
          tone: BrickTone.warning,
          icon: Icons.warning_amber_outlined,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
