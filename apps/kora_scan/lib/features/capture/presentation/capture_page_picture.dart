import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/capture/domain/captured_page.dart';
import 'package:kora_scan/features/capture/presentation/capture_preview.dart';
import 'package:kora_scan/features/capture/presentation/capture_state.dart';
import 'package:kora_scan/features/capture/presentation/capture_text.dart';
import 'package:kora_scan/features/capture/presentation/viewfinder/live_outline_overlay.dart';
import 'package:kora_scan/features/documents/domain/page_corners.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class CapturePagePicture extends ConsumerWidget {
  const new({required this.item, required this.number, super.key});

  final TrayItem item;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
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
          AsyncData(value: Err(:final failure)) => KoraEmptyState(
            icon: Icons.broken_image_outlined,
            title: l10n.captureFailure(failure),
          ),
          AsyncError() => KoraEmptyState(
            icon: Icons.broken_image_outlined,
            title: l10n.captureFailureUnreadable,
          ),
          AsyncLoading() => KoraProgress(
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
    final tokens = context.kora;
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
