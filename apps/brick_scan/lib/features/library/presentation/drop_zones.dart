import 'package:brick_scan/features/library/presentation/library_drag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

bool boxHolds(BuildContext context, Offset global) {
  if (!context.mounted) return false;
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return false;
  return (Offset.zero & box.size).contains(box.globalToLocal(global));
}

class DropZones {
  final _zones = <_LibraryDropZoneState>{};
  ScrollableState? strip;

  DropTarget? at(Offset global) {
    for (final zone in _zones) {
      final within = Scrollable.maybeOf(zone.context);
      if (within != null && !boxHolds(within.context, global)) continue;
      if (boxHolds(zone.context, global)) return zone.widget.target;
    }
    return null;
  }
}

class DropZoneScope extends InheritedWidget {
  const new({required this.zones, required super.child, super.key});

  final DropZones zones;

  static DropZones? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DropZoneScope>()?.zones;

  @override
  bool updateShouldNotify(DropZoneScope oldWidget) => zones != oldWidget.zones;
}

class LibraryDropZone extends ConsumerStatefulWidget {
  const new({required this.target, required this.builder, super.key});

  final DropTarget target;
  final Widget Function(BuildContext context, bool over) builder;

  @override
  ConsumerState<LibraryDropZone> createState() => _LibraryDropZoneState();
}

class _LibraryDropZoneState extends ConsumerState<LibraryDropZone> {
  DropZones? _zones;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final zones = DropZoneScope.maybeOf(context);
    if (zones == _zones) return;
    _zones?._zones.remove(this);
    _zones = zones;
    zones?._zones.add(this);
  }

  @override
  void dispose() {
    _zones?._zones.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final over = ref.watch(
      libraryDragProvider.select((drag) => drag?.over == widget.target),
    );
    return widget.builder(context, over);
  }
}
