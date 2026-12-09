import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/presentation/capture_preview.dart';
import 'package:brick_scan/features/capture/presentation/capture_state.dart';
import 'package:brick_scan/features/capture/presentation/capture_text.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/live_outline_overlay.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CapturePagePicture extends ConsumerWidget {
  const new({required this.item, required this.number, super.key});

  final TrayItem item;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final preview = ref.watch(switch (item) {
      PendingItem(:final page) => capturePagePreviewProvider(page.fileId),
      MadeItem(:final documentId) => madeDocumentPagePreviewProvider(
        documentId,
      ),
    });
    return Padding(
      padding: EdgeInsets.all(tokens.spacing.md),
      child: Center(
        child: switch (preview) {
          AsyncData(value: Ok(value: final bytes)) => Semantics(
            image: true,
            label: l10n.captureTrayItem(number),
            child: ClipRRect(
              borderRadius: tokens.radius.card,
              child: switch (item) {
                PendingItem(:final page) => _OutlinedPhoto(
                  page: page,
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                  ),
                ),
                MadeItem() => Image.memory(
                  bytes,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                ),
              },
            ),
          ),
          AsyncData(value: Err(:final failure)) => BrickEmptyState(
            icon: Icons.broken_image_outlined,
            title: l10n.captureFailure(failure),
          ),
          AsyncError() => BrickEmptyState(
            icon: Icons.broken_image_outlined,
            title: l10n.captureFailureUnreadable,
          ),
          AsyncLoading() => BrickProgress(
            label: l10n.captureTrayItem(number),
            spinner: true,
          ),
        },
      ),
    );
  }
}

class _OutlinedPhoto extends StatelessWidget {
  const new({required this.page, required this.child});

  final CapturedPage page;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final corners = page.detected;
    final (width, height) = (page.width.toDouble(), page.height.toDouble());
    Offset fraction(Offset point) =>
        Offset(point.dx / width, point.dy / height);
    return AspectRatio(
      aspectRatio: width / height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          if (corners != null)
            CustomPaint(
              painter: FractionOutlinePainter(
                corners: PageCorners(
                  topLeft: fraction(corners.topLeft),
                  topRight: fraction(corners.topRight),
                  bottomRight: fraction(corners.bottomRight),
                  bottomLeft: fraction(corners.bottomLeft),
                ),
                color: tokens.colors.primary,
                fill: tokens.colors.primaryTint,
                halo: tokens.colors.scrim,
                width: tokens.spacing.xxs,
                mark: tokens.spacing.md,
              ),
            ),
        ],
      ),
    );
  }
}
