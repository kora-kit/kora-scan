import 'package:brick_scan/features/library/presentation/drop_zones.dart';
import 'package:material_ui/material_ui.dart';

class LibraryItems {
  final _cards = <String, BuildContext>{};

  BuildContext? card(String id) => _cards[id];

  String? cardAt(Offset global) => _holding(_cards, global);

  String? _holding(Map<String, BuildContext> boxes, Offset global) {
    for (final MapEntry(key: id, value: context) in boxes.entries) {
      if (boxHolds(context, global)) return id;
    }
    return null;
  }
}

class LibraryItemScope extends InheritedWidget {
  const new({required this.items, required super.child, super.key});

  final LibraryItems items;

  static LibraryItems? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LibraryItemScope>()?.items;

  @override
  bool updateShouldNotify(LibraryItemScope oldWidget) =>
      items != oldWidget.items;
}

class LibraryItemAnchor extends StatefulWidget {
  const new({required this.id, required this.child, super.key});

  final String id;
  final Widget child;

  @override
  State<LibraryItemAnchor> createState() => _LibraryItemAnchorState();
}

class _LibraryItemAnchorState extends State<LibraryItemAnchor> {
  LibraryItems? _items;

  Map<String, BuildContext>? get _boxes => _items?._cards;

  void _leave(String id) {
    if (_boxes?[id] == context) _boxes?.remove(id);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _leave(widget.id);
    _items = LibraryItemScope.maybeOf(context);
    _boxes?[widget.id] = context;
  }

  @override
  void didUpdateWidget(LibraryItemAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id == widget.id) return;
    _leave(oldWidget.id);
    _boxes?[widget.id] = context;
  }

  @override
  void dispose() {
    _leave(widget.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
