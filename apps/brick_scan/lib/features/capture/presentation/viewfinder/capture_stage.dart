import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/capture/presentation/capture_state.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/guide_overlay.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/live_outline_overlay.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/outline_pill.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/preview_fit.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

class CaptureStage extends StatefulWidget {
  const new({
    required this.preview,
    required this.aspectRatio,
    required this.capture,
    required this.settings,
    required this.onFocus,
    required this.onHoldFocus,
    required this.onZoom,
    required this.onSwipe,
    super.key,
  });

  final Widget Function(Widget overlay) preview;
  final double? Function() aspectRatio;
  final CaptureState capture;
  final CaptureSettings settings;
  final ValueChanged<Offset> onFocus;
  final ValueChanged<Offset> onHoldFocus;
  final ValueChanged<double> onZoom;
  final ValueChanged<bool> onSwipe;

  @override
  State<CaptureStage> createState() => _CaptureStageState();
}

class _CaptureStageState extends State<CaptureStage> {
  double _startZoom = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const centre = Offset(0.5, 0.5);
    return LayoutBuilder(
      builder: (context, box) {
        final picture = coverRect(box.biggest, widget.aspectRatio());
        return Semantics(
          container: true,
          image: true,
          label: l10n.captureCameraView,
          customSemanticsActions: {
            CustomSemanticsAction(label: l10n.captureFocusOnPage): () =>
                widget.onFocus(centre),
            CustomSemanticsAction(label: l10n.captureHoldFocus): () =>
                widget.onHoldFocus(centre),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: widget.capture.storing
                ? null
                : (details) => widget.onFocus(
                    fractionIn(picture, details.localPosition),
                  ),
            onLongPressStart: (details) =>
                widget.onHoldFocus(fractionIn(picture, details.localPosition)),
            onScaleStart: (_) => _startZoom = widget.capture.zoom,
            onScaleUpdate: (details) {
              if (details.pointerCount > 1) {
                widget.onZoom(_startZoom * details.scale);
              }
            },
            onScaleEnd: (details) {
              final speed = details.velocity.pixelsPerSecond;
              if (details.pointerCount <= 1 &&
                  speed.dx.abs() > kMinFlingVelocity &&
                  speed.dx.abs() > speed.dy.abs()) {
                final leading = Directionality.of(context) == TextDirection.ltr
                    ? speed.dx < 0
                    : speed.dx > 0;
                widget.onSwipe(leading);
              }
            },
            child: _CroppedPicture(
              picture: picture,
              child: widget.preview(
                Stack(
                  fit: StackFit.expand,
                  children: [
                    const LiveOutlineOverlay(),
                    if (widget.settings.autoCapture &&
                        !widget.capture.autoPaused &&
                        !widget.capture.full)
                      OutlinePill(turnOver: widget.capture.cardFront != null),
                    GuideOverlay(
                      guide: widget.settings.guide,
                      grid: widget.settings.grid,
                    ),
                    if (widget.capture.focus case final point?)
                      _FocusMark(point: point, held: widget.capture.focusHeld),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CroppedPicture extends StatelessWidget {
  const new({required this.picture, required this.child});

  final Rect picture;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: OverflowBox(
        minWidth: picture.width,
        maxWidth: picture.width,
        minHeight: picture.height,
        maxHeight: picture.height,
        child: child,
      ),
    );
  }
}

class _FocusMark extends StatelessWidget {
  const new({required this.point, required this.held});

  final Offset point;
  final bool held;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final side = tokens.spacing.xxxl;
    return Align(
      alignment: Alignment(point.dx * 2 - 1, point.dy * 2 - 1),
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          key: ValueKey((point, held)),
          tween: Tween(begin: 1, end: held ? 1 : 0),
          duration: tokens.motion.celebrate,
          curve: tokens.motion.exit,
          builder: (context, opacity, child) =>
              Opacity(opacity: opacity, child: child),
          child: Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              border: Border.all(
                color: tokens.colors.warning,
                width: tokens.spacing.xxs,
              ),
              borderRadius: tokens.radius.small,
            ),
            child: held
                ? Icon(Icons.lock_rounded, color: tokens.colors.warning)
                : null,
          ),
        ),
      ),
    );
  }
}

class ZoomReadout extends StatelessWidget {
  const new({
    required this.zoom,
    required this.range,
    required this.closer,
    required this.farther,
    required this.onCloser,
    required this.onFarther,
    required this.onChosen,
    super.key,
  });

  final double zoom;
  final ZoomRange range;
  final double closer;
  final double farther;
  final VoidCallback onCloser;
  final VoidCallback onFarther;
  final ValueChanged<double> onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String shown(double level) =>
        l10n.captureZoomValue(level.toStringAsFixed(1));
    final nearest = range.nearestStop(zoom);
    return Semantics(
      container: true,
      label: l10n.captureZoom,
      value: shown(zoom),
      increasedValue: shown(closer),
      decreasedValue: shown(farther),
      onIncrease: onCloser,
      onDecrease: onFarther,
      child: BrickPillBar<double>(
        pills: [
          for (final stop in range.stops)
            BrickPill(value: stop, label: shown(stop == nearest ? zoom : stop)),
        ],
        selected: nearest,
        onChanged: onChosen,
      ),
    );
  }
}
