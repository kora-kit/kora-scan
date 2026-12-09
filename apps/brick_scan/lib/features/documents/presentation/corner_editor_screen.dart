import 'package:brick_scan/app/accent.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/presentation/corner_canvas.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_controller.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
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

  CornerEditorControllerProvider get _provider =>
      cornerEditorControllerProvider(
        widget.documentId,
        widget.pageId,
        widget.back,
      );

  Future<void> _confirm() async {
    setState(() => _saving = true);
    final failure = await ref.read(_provider.notifier).confirm();
    if (!mounted) return;
    if (failure == null) {
      context.pop();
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
    final editor = ref.watch(_provider);
    final loaded = switch (editor) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    final failure = _failure;
    final problem = loaded?.problem;
    return BrickDarkZone(
      accent: scanAccent,
      child: BrickScaffold(
        immersive: true,
        title: widget.back
            ? l10n.pageAdjustBackCorners
            : l10n.pageAdjustCorners,
        banner: failure != null
            ? BrickStatusBanner(
                message: l10n.documentFailure(failure),
                tone: BrickTone.danger,
                icon: Icons.error_outline,
              )
            : problem != null
            ? BrickStatusBanner(
                message: l10n.cornerProblem(problem),
                tone: BrickTone.warning,
                icon: Icons.warning_amber_outlined,
              )
            : (loaded?.page.erased ?? false) && !widget.back
            ? BrickStatusBanner(
                message: l10n.cornersErasedNote,
                icon: Icons.auto_fix_high_outlined,
              )
            : null,
        body: BrickAsyncView<CornerEditorState>(
          state: switch (editor) {
            AsyncData(value: Ok(:final value)) => BrickLoaded(value),
            AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
            AsyncError() => const BrickLoadFailed(DocumentUnexpected('app')),
            AsyncLoading() => const BrickLoading(),
          },
          isEmpty: (_) => false,
          data: (_, value) => _Editor(
            documentId: widget.documentId,
            editor: value,
            saving: _saving,
            onConfirm: value.problem == null ? _confirm : null,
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

class _Editor extends ConsumerWidget {
  const new({
    required this.documentId,
    required this.editor,
    required this.saving,
    required this.onConfirm,
  });

  final String documentId;
  final CornerEditorState editor;
  final bool saving;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final controller = ref.read(
      cornerEditorControllerProvider(
        documentId,
        editor.page.id,
        editor.back,
      ).notifier,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CornerCanvas(documentId: documentId, editor: editor),
        ),
        SizedBox(height: spacing.sm),
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          alignment: WrapAlignment.center,
          children: [
            if (editor.detected != null)
              BrickButton(
                label: l10n.cornerResetDetected,
                variant: BrickButtonVariant.tonal,
                icon: Icons.auto_fix_high_outlined,
                onPressed: controller.resetToDetected,
              ),
            BrickButton(
              label: l10n.cornerWholeImage,
              variant: BrickButtonVariant.tonal,
              icon: Icons.crop_free,
              onPressed: controller.useWholeImage,
            ),
            BrickButton(
              label: l10n.cornerConfirm,
              icon: Icons.check,
              loading: saving,
              onPressed: onConfirm,
            ),
          ],
        ),
        SizedBox(height: spacing.md),
      ],
    );
  }
}

extension on AppLocalizations {
  String cornerProblem(CornerProblem problem) => switch (problem) {
    CornerProblem.outsideImage => cornerProblemOutside,
    CornerProblem.notConvex => cornerProblemNotConvex,
    CornerProblem.tooSmall => cornerProblemTooSmall,
  };
}
