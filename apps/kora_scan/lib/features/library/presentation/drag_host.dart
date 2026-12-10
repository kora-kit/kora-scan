import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/library/presentation/document_thumbnail.dart';
import 'package:kora_scan/features/library/presentation/drop_zones.dart';
import 'package:kora_scan/features/library/presentation/library_drag.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class LibraryDragHost extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<LibraryDragHost> createState() => _LibraryDragHostState();
}

class _LibraryDragHostState extends State<LibraryDragHost> {
  final _zones = DropZones();

  @override
  Widget build(BuildContext context) => DropZoneScope(
    zones: _zones,
    child: Stack(
      children: [
        widget.child,
        const Positioned.fill(child: _PreviewLayer()),
      ],
    ),
  );
}

class _PreviewLayer extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drag = ref.watch(libraryDragProvider);
    if (drag == null) return const SizedBox.shrink();
    final box = context.findRenderObject();
    final at = box is RenderBox && box.hasSize
        ? box.globalToLocal(drag.position)
        : drag.position;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          children: [
            Positioned(
              left: at.dx,
              top: at.dy - context.kora.spacing.md,
              child: FractionalTranslation(
                translation: const Offset(-0.5, -1),
                child: DragPreview(drag: drag),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DragPreview extends StatelessWidget {
  const new({required this.drag, super.key});

  final LibraryDragState drag;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final spacing = tokens.spacing;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        KoraCard(
          tone: drag.over == null ? KoraCardTone.raised : KoraCardTone.tinted,
          padding: EdgeInsets.all(spacing.sm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DocumentThumbnail(document: drag.lead),
              SizedBox(width: spacing.sm),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: spacing.gridTile),
                child: Text(
                  drag.lead.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.subheadline,
                ),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          top: -spacing.sm,
          end: -spacing.sm,
          child: KoraBadge(
            label: AppLocalizations.of(context)
                .libraryDragCount(drag.documents.length),
            tone: KoraBadgeTone.info,
          ),
        ),
      ],
    );
  }
}
