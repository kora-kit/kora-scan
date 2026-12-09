import 'dart:async';

import 'package:brick_scan/app/accent.dart';
import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/presentation/capture_blocked.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_flows.dart';
import 'package:brick_scan/features/capture/presentation/live_outline.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_viewfinder.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/import/presentation/import_pdfs.dart';
import 'package:brick_scan/features/import/presentation/import_source_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CaptureScreen extends ConsumerStatefulWidget {
  const new({required this.folderId, this.documentId, super.key});

  final String? folderId;
  final String? documentId;

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  late final AppLifecycleListener _lifecycle;

  CaptureTarget get _target =>
      (folderId: widget.folderId, documentId: widget.documentId);

  CaptureController get _controller =>
      ref.read(captureControllerProvider(_target).notifier);

  CaptureFlows get _flows =>
      CaptureFlows(context: context, ref: ref, target: _target);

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

  Future<void> _importInstead() async {
    final source = await showImportSourceSheet(context);
    if (!mounted || source == null) return;
    switch (source) {
      case ImportSource.photos:
        await _importImages();
      case ImportSource.files:
        await importPdfs(context, ref, widget.folderId);
    }
    if (mounted) context.pop();
  }

  Future<void> _importImages() async {
    final title = AppLocalizations.of(context).defaultTitle;
    final documents = folderDocumentsControllerProvider(widget.folderId);
    final kept = ref.listenManual(documents, (_, _) {});
    try {
      await ref.read(documents.future);
      await ref.read(documents.notifier).importImages(title);
    } finally {
      kept.close();
    }
  }

  void _listen() {
    final provider = captureControllerProvider(_target);
    ref
      ..listen(provider.select((capture) => capture.opened), (_, opened) {
        if (opened != null) {
          context.pushReplacement(
            AppRoutes.reviewLocation(opened, fresh: true),
          );
        }
      })
      ..listen(provider.select((capture) => capture.openedAll), (_, opened) {
        if (opened != null) {
          context.pushReplacement(AppRoutes.saveScansLocation(opened));
        }
      })
      ..listen(provider.select((capture) => capture.leftWithDocuments), (
        _,
        left,
      ) {
        if (left != null) context.pop();
      })
      ..listen(provider.select((capture) => capture.items.length), (
        before,
        after,
      ) {
        if (after > (before ?? 0)) unawaited(BrickHaptics.impact());
      })
      ..listen(
        liveOutlineProvider,
        (_, live) => unawaited(
          _controller.outlineChanged(
            live.outline,
            live.hint,
            _flows.title,
            paper: _flows.paper,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final capture = ref.watch(captureControllerProvider(_target));
    _listen();
    final live = capture.phase == CapturePhase.live;
    return PopScope(
      canPop:
          capture.pending.isEmpty &&
          capture.cardFront == null &&
          capture.documentCount == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_flows.close());
      },
      child: BrickDarkZone(
        accent: scanAccent,
        child: BrickScaffold(
          immersive: true,
          padded: !live,
          title: live ? null : l10n.captureScreenTitle,
          body: live
              ? CaptureViewfinder(flows: _flows)
              : CaptureBlocked(
                  phase: capture.phase,
                  onContinue: _controller.continueAfterExplanation,
                  onRetry: _controller.resume,
                  onImport: _importInstead,
                ),
        ),
      ),
    );
  }
}
