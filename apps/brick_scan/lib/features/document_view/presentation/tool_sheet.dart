import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

final class ToolItem<T> {
  const new({
    required this.value,
    required this.label,
    required this.icon,
    this.blockedReason,
    this.destructive = false,
  });

  final T value;
  final String label;
  final IconData icon;
  final String? blockedReason;
  final bool destructive;
}

final class ToolGroup<T> {
  const new({required this.title, required this.items});

  final String title;
  final List<ToolItem<T>> items;
}

abstract final class ToolSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<ToolGroup<T>> groups,
  }) => BrickBottomSheet.show<T>(
    context: context,
    title: title,
    grouped: true,
    builder: (_) => _ToolGroups<T>(groups: groups),
  );
}

class _ToolGroups<T> extends StatelessWidget {
  const new({required this.groups});

  final List<ToolGroup<T>> groups;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final group in groups)
        BrickListSection(
          header: group.title,
          children: [for (final item in group.items) _ToolRow<T>(item: item)],
        ),
    ],
  );
}

class _ToolRow<T> extends StatelessWidget {
  const new({required this.item});

  final ToolItem<T> item;

  @override
  Widget build(BuildContext context) {
    final reason = item.blockedReason;
    return BrickListItem(
      title: item.label,
      subtitle: reason,
      icon: item.icon,
      muted: reason != null,
      destructive: item.destructive && reason == null,
      showChevron: false,
      onTap: reason == null
          ? () => Navigator.of(context).pop(item.value)
          : () => BrickToast.show(context, message: reason),
    );
  }
}
