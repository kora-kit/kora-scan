import 'dart:async';

import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/domain/hint_tracker.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_flows.dart';
import 'package:brick_scan/features/capture/presentation/capture_settings_controller.dart';
import 'package:brick_scan/features/capture/presentation/live_outline.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_bottom_bar.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_flights.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_guide_extras.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_keys.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_mode_row.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_stage.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_status_band.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_top_bar.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CaptureViewfinder extends ConsumerWidget {
  const new({required this.flows, super.key});

  final CaptureFlows flows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.brick.spacing;
    final target = flows.target;
    final capture = ref.watch(captureControllerProvider(target));
    final controller = ref.read(captureControllerProvider(target).notifier);
    final settings =
        ref.watch(captureSettingsControllerProvider).value ??
        const CaptureSettings();
    final live = ref.watch(liveOutlineProvider);
    final guides = [
      CaptureGuide.document,
      if (!capture.addingToDocument) ...[
        CaptureGuide.idCard,
        CaptureGuide.book,
        CaptureGuide.businessCard,
      ],
    ];
    final idle = !capture.storing;
    final shutter = capture.full || !idle ? null : flows.shutter;
    return CaptureKeys(
      onShutter: shutter,
      child: CaptureFlights(
        target: target,
        aspectRatio: () => ref.read(pageCameraProvider).previewAspectRatio,
        builder: (context, anchors) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CaptureTopBar(
              capture: capture,
              light: settings.light,
              dark: live.hint == CaptureHint.dark,
              onClose: () => unawaited(flows.close()),
              onLight: () => unawaited(controller.cycleLight()),
              onSettings: () => unawaited(flows.openSettings()),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing.sm),
                child: _StageFrame(
                  key: anchors.stage,
                  flows: flows,
                  settings: settings,
                  live: live,
                  guides: guides,
                ),
              ),
            ),
            SizedBox(height: spacing.sm),
            if (capture.pending.isEmpty)
              CaptureGuideChips(
                guide: settings.guide,
                guides: guides,
                onChanged: idle
                    ? (guide) => unawaited(flows.chooseGuide(guide))
                    : null,
              )
            else
              CaptureGuideName(guide: settings.guide),
            SizedBox(height: spacing.xs),
            CaptureSwitches(
              settings: settings,
              showSession: !capture.addingToDocument && capture.pending.isEmpty,
              onAuto: (on) => unawaited(flows.setAuto(on: on)),
              onSession: (on) => unawaited(flows.setSeparate(on: on)),
            ),
            Padding(
              padding: EdgeInsets.all(spacing.md),
              child: CaptureBottomBar(
                capture: capture,
                settings: settings,
                steadiness: live.outline.fresh ? live.outline.steadiness : 0,
                anchors: anchors,
                onShutter: () => unawaited(flows.shutter()),
                onTray: () => unawaited(flows.openPages()),
                onImport: () => unawaited(flows.importIntoScan()),
                onDiscard: () => unawaited(flows.discardScan()),
                onDone: () => unawaited(flows.done()),
                onUndo: () => unawaited(controller.undoRemove()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageFrame extends ConsumerWidget {
  const new({
    required this.flows,
    required this.settings,
    required this.live,
    required this.guides,
    super.key,
  });

  final CaptureFlows flows;
  final CaptureSettings settings;
  final LiveView live;
  final List<CaptureGuide> guides;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = flows.target;
    final capture = ref.watch(captureControllerProvider(target));
    final controller = ref.read(captureControllerProvider(target).notifier);
    return ClipRRect(
      borderRadius: context.brick.radius.card,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CaptureStage(
            preview: (overlay) =>
                ref.read(pageCameraProvider).preview(overlay: overlay),
            aspectRatio: () => ref.read(pageCameraProvider).previewAspectRatio,
            capture: capture,
            settings: settings,
            onFocus: (point) => unawaited(controller.focusAt(point)),
            onHoldFocus: (point) => unawaited(controller.holdFocusAt(point)),
            onZoom: (level) => unawaited(controller.zoomTo(level)),
            onSwipe: (leading) =>
                flows.swipeGuide(leading: leading, guides: guides),
          ),
          _Overlays(
            flows: flows,
            settings: settings,
            live: live,
            onDismiss: controller.dismissNote,
          ),
        ],
      ),
    );
  }
}

class _Overlays extends ConsumerWidget {
  const new({
    required this.flows,
    required this.settings,
    required this.live,
    required this.onDismiss,
  });

  final CaptureFlows flows;
  final CaptureSettings settings;
  final LiveView live;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.brick.spacing;
    final target = flows.target;
    final capture = ref.watch(captureControllerProvider(target));
    final controller = ref.read(captureControllerProvider(target).notifier);
    return Padding(
      padding: EdgeInsets.all(spacing.md),
      child: Column(
        children: [
          GestureDetector(
            onTap: capture.note == null ? null : onDismiss,
            child: CaptureStatusBand(
              capture: capture,
              settings: settings,
              live: live,
            ),
          ),
          const Spacer(),
          if (capture.zoomRange.zooms)
            ZoomReadout(
              zoom: capture.zoom,
              range: capture.zoomRange,
              closer: capture.zoomCloser,
              farther: capture.zoomFarther,
              onCloser: () => unawaited(controller.zoomStep(closer: true)),
              onFarther: () => unawaited(controller.zoomStep(closer: false)),
              onChosen: (level) => unawaited(controller.zoomTo(level)),
            ),
          if (capture.retaking != null) ...[
            SizedBox(height: spacing.xs),
            BrickButton(
              label: AppLocalizations.of(context).captureCancelRetake,
              icon: Icons.close_rounded,
              variant: BrickButtonVariant.secondary,
              size: BrickButtonSize.small,
              onPressed: controller.cancelRetake,
            ),
          ],
          if (capture.autoPaused) ...[
            SizedBox(height: spacing.xs),
            BrickButton(
              label: AppLocalizations.of(context).captureKeepGoing,
              icon: Icons.play_arrow_rounded,
              variant: BrickButtonVariant.secondary,
              size: BrickButtonSize.small,
              onPressed: flows.keepGoing,
            ),
          ],
          if (capture.codes.isNotEmpty) ...[
            SizedBox(height: spacing.xs),
            BrickButton(
              label: AppLocalizations.of(context)
                  .captureCodesFound(capture.codes.length),
              icon: Icons.qr_code_2,
              variant: BrickButtonVariant.secondary,
              size: BrickButtonSize.small,
              onPressed: () => unawaited(flows.openCodes()),
            ),
          ],
          SizedBox(height: spacing.xs),
          CaptureGuideExtras(
            capture: capture,
            settings: settings,
            rightFirst: flows.rightFirst,
            onSkipBack: () => unawaited(flows.skipBack()),
            onRetakeFront: () => unawaited(controller.retakeFront()),
            onRightFirst: (on) => unawaited(flows.setRightFirst(on: on)),
          ),
        ],
      ),
    );
  }
}
