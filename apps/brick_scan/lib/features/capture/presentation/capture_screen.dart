import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/presentation/capture_actions.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_failure_text.dart';
import 'package:brick_scan/features/capture/presentation/capture_mode_choice.dart';
import 'package:brick_scan/features/capture/presentation/capture_tray.dart';
import 'package:brick_scan/features/capture/presentation/live_outline_overlay.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _Leave { keep, discard }

class CaptureScreen extends ConsumerStatefulWidget {
  const new({required this.folderId, super.key});

  final String? folderId;

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  late final AppLifecycleListener _lifecycle;

  CaptureController get _controller =>
      ref.read(captureControllerProvider(widget.folderId).notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _controller.pause(),
      onShow: () => _controller.resume(),
    );
    unawaited(Future.microtask(_controller.start));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final l10n = AppLocalizations.of(context);
    final capture = ref.read(captureControllerProvider(widget.folderId));
    final started = capture.startedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final result = await _controller.finish(
      l10n.defaultTitle(started, capture.pages.length),
    );
    if (!mounted) return;
    if (result case Ok(value: final id)) {
      context.pushReplacement(AppRoutes.documentPath(id));
    }
  }

  Future<void> _importInstead() async {
    final title = AppLocalizations.of(context).defaultTitle;
    final documents = folderDocumentsControllerProvider(widget.folderId);
    final kept = ref.listenManual(documents, (_, _) {});
    try {
      await ref.read(documents.future);
      await ref.read(documents.notifier).importImages(title);
    } finally {
      kept.close();
    }
    if (mounted) context.pop();
  }

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    final choice = await BrickActionSheet.show<_Leave>(
      context: context,
      title: l10n.captureLeaveTitle,
      actions: [
        BrickSheetAction(
          value: _Leave.keep,
          label: l10n.captureKeepAsScan,
          icon: Icons.save_outlined,
        ),
        BrickSheetAction(
          value: _Leave.discard,
          label: l10n.captureDiscardPages,
          icon: Icons.delete_outline,
          destructive: true,
        ),
      ],
    );
    switch (choice) {
      case _Leave.keep:
        await _finish();
      case _Leave.discard:
        await _controller.discardAll();
        if (mounted) context.pop();
      case null:
        break;
    }
  }

  PageSize get _cardPaper => switch (ExportPaper.defaultFor(
    Localizations.localeOf(context).countryCode,
  )) {
    ExportPaper.letter => PageSize.letter,
    _ => PageSize.a4,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final capture = ref.watch(captureControllerProvider(widget.folderId));
    ref.listen(
      captureControllerProvider(widget.folderId).select((c) => c.madeCard),
      (_, made) {
        if (made != null) context.pushReplacement(AppRoutes.documentPath(made));
      },
    );
    final failure = capture.failure;
    return PopScope(
      canPop: capture.pages.isEmpty || capture.perCapture,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_leave());
      },
      child: BrickScaffold(
        title: l10n.captureScreenTitle,
        banner: switch ((failure, capture.full, capture.idCard)) {
          (final failure?, _, _) => BrickStatusBanner(
            message: l10n.captureFailure(failure),
            tone: BrickTone.danger,
            icon: Icons.error_outline,
          ),
          (null, true, _) => BrickStatusBanner(
            message: l10n.captureFull,
            tone: BrickTone.warning,
            icon: Icons.info_outline,
          ),
          (null, false, true) when capture.phase == CapturePhase.live =>
            BrickStatusBanner(
              message: l10n.captureCardHint,
              icon: Icons.badge_outlined,
            ),
          _ => null,
        },
        primaryAction: capture.phase == CapturePhase.live
            ? CaptureLiveActions(
                capture: capture,
                onCapture: () => _controller.capture(
                  AppLocalizations.of(context).defaultTitle,
                  paper: _cardPaper,
                ),
                onSkipBack: () => _controller.finishCard(
                  AppLocalizations.of(context).defaultTitle,
                  paper: _cardPaper,
                ),
                onCancelRetake: _controller.cancelRetake,
                onFinish: _finish,
                onDone: context.pop,
              )
            : null,
        body: switch (capture.phase) {
          CapturePhase.starting || CapturePhase.paused => Center(
            child: BrickProgress(label: l10n.captureOpening),
          ),
          CapturePhase.explaining => BrickEmptyState(
            icon: Icons.photo_camera_outlined,
            title: l10n.captureIntroTitle,
            message: l10n.captureIntroMessage,
            action: CaptureChoices(
              primary: l10n.captureIntroContinue,
              onPrimary: _controller.continueAfterExplanation,
              onImport: _importInstead,
            ),
          ),
          CapturePhase.denied => BrickEmptyState(
            icon: Icons.no_photography_outlined,
            title: l10n.captureDeniedTitle,
            message: l10n.captureDeniedMessage,
            action: CaptureChoices(onImport: _importInstead),
          ),
          CapturePhase.unavailable => BrickEmptyState(
            icon: Icons.no_photography_outlined,
            title: l10n.captureUnavailableTitle,
            message: l10n.captureUnavailableMessage,
            action: CaptureChoices(onImport: _importInstead),
          ),
          CapturePhase.live => _Live(
            folderId: widget.folderId,
            capture: capture,
          ),
        },
      ),
    );
  }
}

class _Live extends ConsumerWidget {
  const new({required this.folderId, required this.capture});

  final String? folderId;
  final CaptureState capture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.brick;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CaptureModeChoice(folderId: folderId, capture: capture),
        SizedBox(height: tokens.spacing.sm),
        Expanded(
          child: ClipRRect(
            borderRadius: tokens.radius.card,
            child: ref
                .read(pageCameraProvider)
                .preview(overlay: const LiveOutlineOverlay()),
          ),
        ),
        if (capture.pages.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.sm),
          CaptureTray(
            folderId: folderId,
            pages: capture.pages,
            documentIds: capture.perCapture ? capture.documentIds : const [],
          ),
        ],
      ],
    );
  }
}
