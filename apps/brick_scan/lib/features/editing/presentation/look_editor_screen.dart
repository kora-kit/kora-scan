import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/editing/presentation/discard_sheet.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_body.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LookEditorScreen extends ConsumerStatefulWidget {
  const new({required this.documentId, required this.pageId, super.key});

  final String documentId;
  final String pageId;

  @override
  ConsumerState<LookEditorScreen> createState() => _LookEditorScreenState();
}

class _LookEditorScreenState extends ConsumerState<LookEditorScreen> {
  bool _saving = false;
  bool _leaving = false;

  LookEditorControllerProvider get _provider =>
      lookEditorControllerProvider(widget.documentId, widget.pageId);

  void _leave({required bool saved}) {
    setState(() => _leaving = true);
    context.pop(saved);
  }

  Future<void> _confirm(LookEditorState editor) async {
    setState(() => _saving = true);
    final failure = await ref.read(_provider.notifier).confirm();
    if (!mounted) return;
    if (failure == null) return _leave(saved: editor.changed);
    setState(() => _saving = false);
  }

  Future<void> _close(LookEditorState editor) async {
    if (!editor.changed) return _leave(saved: false);
    final choice = await DiscardSheet.showTool(context, canSave: true);
    if (!mounted) return;
    switch (choice) {
      case DiscardChoice.keepEditing:
        return;
      case DiscardChoice.discard:
        _leave(saved: false);
      case DiscardChoice.save:
        await _confirm(editor);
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
    return PopScope<bool>(
      canPop: _leaving || !(loaded?.changed ?? false),
      onPopInvokedWithResult: (popped, _) {
        if (!popped && loaded != null) unawaited(_close(loaded));
      },
      child: BrickScaffold(
        immersive: true,
        padded: false,
        title: loaded == null ? l10n.editingLook : null,
        body: BrickAsyncView<LookEditorState>(
          state: switch (editor) {
            AsyncData(value: Ok(:final value)) => BrickLoaded(value),
            AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
            AsyncError() => const BrickLoadFailed(DocumentUnexpected('app')),
            AsyncLoading() => const BrickLoading(),
          },
          isEmpty: (_) => false,
          data: (_, value) => LookEditorBody(
            editor: value,
            controller: ref.read(_provider.notifier),
            saving: _saving,
            onClose: () => _close(value),
            onDone: () => _confirm(value),
          ),
          empty: (_) => const SizedBox.shrink(),
          error: (_, failure) => _LoadFailed(
            failure: failure is DocumentFailure
                ? failure
                : const DocumentUnexpected('app'),
            onRetry: () => ref.invalidate(_provider),
          ),
        ),
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const new({required this.failure, required this.onRetry});

  final DocumentFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: BrickStatusBanner(
        message: l10n.documentFailure(failure),
        tone: BrickTone.danger,
        icon: Icons.error_outline,
        action: failure is DocumentPdfPageFixed
            ? null
            : BrickButton(
                label: l10n.vaultRetry,
                variant: BrickButtonVariant.secondary,
                size: BrickButtonSize.small,
                onPressed: onRetry,
              ),
      ),
    );
  }
}
