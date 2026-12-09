import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/domain/page_straightening.dart';
import 'package:brick_scan/features/capture/presentation/capture_preview.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/straightened_picture.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CaptureFlightPicture extends ConsumerStatefulWidget {
  const new({
    required this.page,
    required this.documentId,
    required this.from,
    required this.to,
    required this.travels,
    required this.onLanded,
    super.key,
  });

  final CapturedPage page;
  final String? documentId;
  final Rect from;
  final Rect to;
  final bool travels;
  final VoidCallback onLanded;

  @override
  ConsumerState<CaptureFlightPicture> createState() =>
      _CaptureFlightPictureState();
}

class _CaptureFlightPictureState extends ConsumerState<CaptureFlightPicture>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;
  Uint8List? _bytes;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onLanded();
      });
  }

  void _loaded(AsyncValue<Result<Uint8List, Object>> preview) {
    switch (preview) {
      case AsyncData(value: Ok(:final value)):
        if (_bytes != null) return;
        _bytes = value;
        _progress.forward();
      case AsyncData() || AsyncError():
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onLanded();
        });
      case AsyncLoading():
        break;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.brick.motion;
    _progress.duration = widget.travels ? motion.slow : motion.standard;
    if (_listening) return;
    _listening = true;
    final preview = switch (widget.documentId) {
      final documentId? => madeDocumentPagePreviewProvider(documentId),
      null => capturePagePreviewProvider(widget.page.fileId),
    };
    ref.listenManual(preview, (_, next) => setState(() => _loaded(next)));
    _loaded(ref.read(preview));
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes == null) return const SizedBox.shrink();
    final tokens = context.brick;
    final size = widget.page.straightenedSize;
    final picture = ClipRRect(
      borderRadius: tokens.radius.small,
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox.fromSize(
          size: size,
          child: widget.documentId == null
              ? StraightenedPicture(bytes: bytes, page: widget.page)
              : Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                ),
        ),
      ),
    );
    final eased = CurvedAnimation(
      parent: _progress,
      curve: tokens.motion.emphasized,
    );
    if (!widget.travels) {
      return Positioned.fromRect(
        rect: widget.to,
        child: FadeTransition(opacity: eased, child: picture),
      );
    }
    return AnimatedBuilder(
      animation: eased,
      builder: (context, child) => Positioned.fromRect(
        rect: Rect.lerp(widget.from, widget.to, eased.value) ?? widget.to,
        child: child ?? const SizedBox.shrink(),
      ),
      child: picture,
    );
  }
}

class ShutterFlash extends StatelessWidget {
  const new({required this.over, super.key});

  final Rect over;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Positioned.fromRect(
      rect: over,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: tokens.motion.pressOpacity, end: 0),
        duration: tokens.motion.standard,
        curve: tokens.motion.exit,
        builder: (context, opacity, child) =>
            Opacity(opacity: opacity, child: child),
        child: ClipRRect(
          borderRadius: tokens.radius.card,
          child: ColoredBox(color: tokens.colors.onSurface),
        ),
      ),
    );
  }
}
