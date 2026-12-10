import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/library/presentation/library_controllers.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class DocumentThumbnail extends ConsumerWidget {
  const new({
    required this.document,
    this.badges = const [],
    this.large = false,
    super.key,
  });

  final ScanDocument document;
  final List<Widget> badges;
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.kora;
    final bytes = switch (ref.watch(
      libraryThumbnailProvider(document.id, document.changedAt),
    )) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    final tile = ExcludeSemantics(
      child: ClipRRect(
        borderRadius: large ? tokens.radius.card : tokens.radius.small,
        child: KoraMediaTile(
          placeholderIcon: Icons.description_outlined,
          image: bytes == null ? null : MemoryImage(bytes),
          badges: badges,
        ),
      ),
    );
    if (large) return tile;
    return SizedBox(
      width: tokens.spacing.xxl + tokens.spacing.sm,
      height: tokens.spacing.xxxl + tokens.spacing.sm,
      child: tile,
    );
  }
}
