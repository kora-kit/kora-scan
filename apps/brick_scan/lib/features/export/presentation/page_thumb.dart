import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'page_thumb.g.dart';

const thumbSide = 320;
const viewerSide = 2048;

@riverpod
Future<Uint8List?> toolPageImage(Ref ref, String pageId, int side) async {
  final rendered = await ref
      .read(documentRepositoryProvider)
      .renderPage(pageId, side);
  return switch (rendered) {
    Ok(:final value) => value,
    Err() => null,
  };
}

class PageThumb extends ConsumerWidget {
  const new({
    required this.pageId,
    required this.label,
    this.onTap,
    this.onLongPress,
    this.badges = const [],
    this.caption,
    this.selected = false,
    this.dimmed = false,
    super.key,
  });

  final String pageId;
  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final List<Widget> badges;
  final String? caption;
  final bool selected;
  final bool dimmed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.brick;
    final bytes = ref.watch(toolPageImageProvider(pageId, thumbSide)).value;
    final tile = AspectRatio(
      aspectRatio: 3 / 4,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: tokens.radius.small,
          border: Border.all(
            color: selected ? tokens.colors.primary : tokens.colors.separator,
            width: selected ? tokens.spacing.xs : tokens.spacing.hairline,
          ),
        ),
        child: ClipRRect(
          borderRadius: tokens.radius.small,
          child: AnimatedOpacity(
            opacity: dimmed ? tokens.motion.pressOpacity : 1,
            duration: tokens.motion.fast,
            child: BrickMediaTile(
              placeholderIcon: Icons.description_outlined,
              image: bytes == null ? null : MemoryImage(bytes),
              badges: badges,
              caption: caption,
            ),
          ),
        ),
      ),
    );
    return Semantics(
      selected: selected,
      image: true,
      child: BrickPressable(
        onTap: onTap,
        onLongPress: onLongPress,
        semanticLabel: label,
        borderRadius: tokens.radius.small,
        child: ExcludeSemantics(child: tile),
      ),
    );
  }
}
