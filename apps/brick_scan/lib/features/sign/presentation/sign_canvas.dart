import 'dart:math' as math;
import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/presentation/placement_box.dart';
import 'package:brick_scan/features/sign/presentation/sign_controller.dart';
import 'package:brick_scan/features/sign/presentation/signature_library.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SignCanvas extends ConsumerWidget {
  const new({
    required this.documentId,
    required this.pageId,
    required this.page,
    super.key,
  });

  final String documentId;
  final String pageId;
  final SignPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = signControllerProvider(documentId);
    final sign = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final gap = context.brick.spacing.minTapTarget;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math
            .max(
              0,
              math.min(
                (constraints.maxWidth - gap) / page.width,
                (constraints.maxHeight - gap) / page.height,
              ),
            )
            .toDouble();
        final size = Size(page.width * scale, page.height * scale);
        return Center(
          child: SizedBox.fromSize(
            size: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => controller.select(null),
                    child: Image.memory(
                      page.bytes,
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                for (final (index, placement) in sign.placements.indexed)
                  if (placement.pageId == pageId)
                    Positioned(
                      left: placement.left * size.width,
                      top: placement.top * size.height,
                      width: placement.width * size.width,
                      height: placement.heightOn(page.aspect) * size.height,
                      child: _Placed(
                        signatureId: placement.signatureId,
                        text: placement.text,
                        drawn: sign.drawn?.ink,
                        builder: (ink) => PlacementBox(
                          placement: placement,
                          ink: ink,
                          selected: sign.selected == index,
                          pageSize: size,
                          onSelect: () => controller.select(index),
                          onMove: (dx, dy) =>
                              controller.move(index, dx, dy, page.aspect),
                          onResize: (dw) =>
                              controller.resize(index, dw, page.aspect),
                          onTurn: (degrees) => controller.turn(index, degrees),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Placed extends ConsumerWidget {
  const new({
    required this.signatureId,
    required this.text,
    required this.drawn,
    required this.builder,
  });

  final String? signatureId;
  final String? text;
  final Uint8List? drawn;
  final Widget Function(ImageProvider? ink) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = this.text;
    if (text != null) {
      return builder(switch (ref.watch(stampInkProvider(text)).value) {
        Ok(:final value) => MemoryImage(value.ink),
        _ => null,
      });
    }
    final id = signatureId;
    if (id == null) {
      final drawn = this.drawn;
      return builder(drawn == null ? null : MemoryImage(drawn));
    }
    final ink = ref.watch(signatureInkProvider(id)).value;
    return builder(switch (ink) {
      Ok(:final value) => MemoryImage(value),
      _ => null,
    });
  }
}
