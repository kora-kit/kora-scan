import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_preview.dart';
import 'package:brick_scan/features/capture/presentation/capture_state.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/steady_shutter.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CaptureBottomBar extends StatelessWidget {
  const new({
    required this.capture,
    required this.settings,
    required this.steadiness,
    required this.onShutter,
    required this.onTray,
    required this.onImport,
    required this.onDone,
    required this.onUndo,
    super.key,
  });

  final CaptureState capture;
  final CaptureSettings settings;
  final double steadiness;
  final VoidCallback onShutter;
  final VoidCallback onTray;
  final VoidCallback onImport;
  final VoidCallback onDone;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final idle = !capture.storing;
    final hasItems = capture.items.isNotEmpty;
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.xs,
            children: [
              if (capture.removed != null)
                BrickIconButton(
                  icon: Icons.undo_rounded,
                  label: l10n.captureUndoRemove,
                  onPressed: onUndo,
                )
              else if (hasItems)
                _TrayThumb(capture: capture, onPressed: onTray),
              BrickIconButton(
                icon: Icons.add_photo_alternate_outlined,
                label: l10n.captureImport,
                onPressed: idle && !capture.full ? onImport : null,
              ),
            ],
          ),
        ),
        SteadyShutter(
          label: _shutterLabel(l10n),
          hint: l10n.capturePagesSoFar(capture.pageCount),
          steadiness: settings.autoCapture ? steadiness : null,
          busy: capture.storing,
          onPressed: capture.full ? null : onShutter,
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: hasItems
                ? _DoneButton(
                    capture: capture,
                    onPressed: idle && capture.retaking == null ? onDone : null,
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  String _shutterLabel(AppLocalizations l10n) =>
      switch ((capture.retaking, settings.guide, capture.cardFront)) {
        (final index?, _, _) => l10n.captureRetakeShutter(index + 1),
        (null, CaptureGuide.idCard, null) => l10n.captureCardFront,
        (null, CaptureGuide.idCard, _) => l10n.captureCardBack,
        (null, CaptureGuide.book, _) => l10n.captureBookShutter,
        (null, CaptureGuide.businessCard, _) => l10n.captureBusinessShutter,
        (null, CaptureGuide.document, _) => l10n.captureShutter,
      };
}

class _TrayThumb extends ConsumerWidget {
  const new({required this.capture, required this.onPressed});

  final CaptureState capture;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final last = capture.items.last;
    final preview = ref.watch(switch (last) {
      PendingItem(:final page) => capturePreviewProvider(page.fileId),
      MadeItem(:final documentId) => madeDocumentPreviewProvider(documentId),
    });
    final count = capture.items.length;
    return BrickIconButton(
      icon: Icons.photo_library_outlined,
      label: capture.pending.isEmpty
          ? l10n.captureTrayDocuments(count)
          : l10n.captureTrayPages(capture.pageCount),
      shape: BrickIconButtonShape.square,
      badge: '${capture.pageCount}',
      image: switch (preview) {
        AsyncData(value: Ok(:final value)) => MemoryImage(value),
        _ => null,
      },
      onPressed: onPressed,
    );
  }
}

class _DoneButton extends StatelessWidget {
  const new({required this.capture, required this.onPressed});

  final CaptureState capture;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = capture.pending.isEmpty
        ? l10n.captureDoneDocuments(capture.documentCount)
        : l10n.captureDone(capture.pendingPageCount);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: BrickRoundButton(
        icon: Icons.check_rounded,
        label: l10n.captureDoneShort,
        tone: BrickRoundTone.accent,
        onPressed: onPressed,
      ),
    );
  }
}
