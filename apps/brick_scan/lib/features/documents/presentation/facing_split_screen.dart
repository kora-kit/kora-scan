import 'dart:async';
import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/features/documents/presentation/facing_split_line.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/editing/presentation/discard_sheet.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FacingSplitScreen extends ConsumerStatefulWidget {
  const new({required this.documentId, required this.pageId, super.key});

  final String documentId;
  final String pageId;

  @override
  ConsumerState<FacingSplitScreen> createState() => _FacingSplitScreenState();
}

class _FacingSplitScreenState extends ConsumerState<FacingSplitScreen> {
  double _splitAt = 0.5;
  bool _rightFirst = false;
  bool _saving = false;
  DocumentFailure? _failure;
  bool _leaving = false;

  bool get _changed => _splitAt != 0.5 || _rightFirst;

  void _leave() {
    setState(() => _leaving = true);
    context.pop();
  }

  Future<void> _cancel() async {
    final choice = await DiscardSheet.showTool(context, canSave: true);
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

  Future<void> _confirm() async {
    setState(() => _saving = true);
    final failure = await ref
        .read(documentControllerProvider(widget.documentId).notifier)
        .splitFacingPages(
          widget.pageId,
          splitAt: _splitAt,
          rightFirst: _rightFirst,
        );
    if (!mounted) return;
    if (failure == null) {
      await ref.read(editHistoryProvider(widget.documentId).notifier).changed();
      if (mounted) _leave();
      return;
    }
    setState(() {
      _failure = failure;
      _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final document = ref.watch(documentControllerProvider(widget.documentId));
    final page = switch (document) {
      AsyncData(value: Ok(:final value)) =>
        value.pages.where((page) => page.id == widget.pageId).firstOrNull,
      _ => null,
    };
    final failure = _failure;
    return PopScope(
      canPop: _leaving || !_changed,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_cancel());
      },
      child: BrickScaffold(
        title: l10n.facingSplitTitle,
        banner: failure == null
            ? null
            : BrickStatusBanner(
                message: l10n.documentFailure(failure),
                tone: BrickTone.danger,
                icon: Icons.error_outline,
              ),
        primaryAction: BrickButton(
          label: l10n.facingSplitConfirm,
          icon: Icons.check,
          loading: _saving,
          expand: true,
          onPressed: page == null ? null : _confirm,
        ),
        body: BrickAsyncView<ScanPage>(
          state: switch (document) {
            AsyncLoading() => const BrickLoading(),
            AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
            AsyncError() => const BrickLoadFailed(DocumentUnexpected('app')),
            _ when page == null => const BrickLoadFailed(
              DocumentPageNotFound(),
            ),
            _ => BrickLoaded(page),
          },
          isEmpty: (_) => false,
          data: (_, page) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _SplitPreview(
                  page: page,
                  splitAt: _splitAt,
                  onChanged: (value) => setState(() => _splitAt = value),
                ),
              ),
              SizedBox(height: spacing.sm),
              BrickSegmentedChoice<bool>(
                segments: [
                  BrickSegment(value: false, label: l10n.facingSplitLeftFirst),
                  BrickSegment(value: true, label: l10n.facingSplitRightFirst),
                ],
                selected: _rightFirst,
                onChanged: (value) => setState(() => _rightFirst = value),
              ),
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
    );
  }
}

class _SplitPreview extends ConsumerWidget {
  const new({
    required this.page,
    required this.splitAt,
    required this.onChanged,
  });

  final ScanPage page;
  final double splitAt;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preview = ref.watch(pagePreviewProvider(page));
    return switch (preview) {
      AsyncData(value: Ok(:final value)) => Center(
        child: _PreviewWithLine(
          bytes: value,
          splitAt: splitAt,
          onChanged: onChanged,
        ),
      ),
      AsyncData(value: Err()) || AsyncError() => Center(
        child: Icon(
          Icons.broken_image_outlined,
          semanticLabel: AppLocalizations.of(context).facingSplitNoPreview,
        ),
      ),
      _ => Center(
        child: BrickProgress(
          label: AppLocalizations.of(context).facingSplitLoading,
        ),
      ),
    };
  }
}

class _PreviewWithLine extends StatelessWidget {
  const new({
    required this.bytes,
    required this.splitAt,
    required this.onChanged,
  });

  final Uint8List bytes;
  final double splitAt;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.memory(bytes, excludeFromSemantics: true),
        Positioned.fill(
          child: FacingSplitLine(splitAt: splitAt, onChanged: onChanged),
        ),
      ],
    );
  }
}
