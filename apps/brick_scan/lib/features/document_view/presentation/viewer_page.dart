import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/zoom.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/features/text/presentation/match_painter.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ViewerPage extends ConsumerStatefulWidget {
  const new({
    required this.page,
    required this.count,
    required this.matches,
    required this.focused,
    required this.onZoomed,
    required this.onTap,
    super.key,
  });

  final ScanPage page;
  final int count;
  final List<FoundLine> matches;
  final FoundLine? focused;
  final ValueChanged<bool> onZoomed;
  final VoidCallback onTap;

  @override
  ConsumerState<ViewerPage> createState() => _ViewerPageState();
}

class _ViewerPageState extends ConsumerState<ViewerPage> {
  final _zoom = TransformationController();
  Offset _tapAt = Offset.zero;
  double _max = maxPixelZoom;

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  bool get _zoomed => _zoom.value.getMaxScaleOnAxis() > 1.01;

  void _set(Matrix4 value) {
    _zoom.value = value;
    widget.onZoomed(_zoomed);
  }

  void _toggle() {
    if (_zoomed) return _set(Matrix4.identity());
    final scale = readingZoom(_max);
    final at = _tapAt;
    _set(
      Matrix4.identity()
        ..translateByDouble(-at.dx * (scale - 1), -at.dy * (scale - 1), 0, 1)
        ..scaleByDouble(scale, scale, 1, 1),
    );
  }

  void _step(double by) {
    final current = _zoom.value.getMaxScaleOnAxis();
    final next = (current * by).clamp(1.0, _max);
    _set(Matrix4.identity()..scaleByDouble(next, next, 1, 1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final page = widget.page;
    final preview = ref.watch(pagePreviewProvider(page));
    return LayoutBuilder(
      builder: (context, box) {
        _max = maxZoom(
          imageWidth: page.width,
          imageHeight: page.height,
          boxWidth: box.maxWidth,
          boxHeight: box.maxHeight,
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        );
        return Semantics(
          image: true,
          label: l10n.documentPageOf(page.position + 1, widget.count),
          onIncrease: () => _step(1.5),
          onDecrease: () => _step(1 / 1.5),
          child: GestureDetector(
            onTap: widget.onTap,
            onDoubleTapDown: (details) => _tapAt = details.localPosition,
            onDoubleTap: _toggle,
            child: InteractiveViewer(
              transformationController: _zoom,
              maxScale: _max,
              onInteractionEnd: (_) => widget.onZoomed(_zoomed),
              child: Center(
                child: switch (preview) {
                  AsyncData(value: Ok(:final value)) => Stack(
                    children: [
                      Image.memory(value, gaplessPlayback: true),
                      if (widget.matches.isNotEmpty)
                        Positioned.fill(
                          child: CustomPaint(
                            painter: MatchPainter(
                              lines: widget.matches,
                              focused: widget.focused ?? widget.matches.first,
                              color: tokens.colors.primary,
                              width: tokens.spacing.xxs,
                              focusedWidth: tokens.spacing.xs,
                            ),
                          ),
                        ),
                    ],
                  ),
                  AsyncData(value: Err()) || AsyncError() => Icon(
                    Icons.broken_image_outlined,
                    color: tokens.colors.muted,
                  ),
                  _ => BrickSkeleton.block(
                    width: box.maxWidth * 0.7,
                    height: box.maxHeight * 0.7,
                  ),
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
