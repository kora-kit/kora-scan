List<String> movedBy(List<String> order, Set<String> chosen, int offset) {
  final next = [...order];
  final indices = [
    for (final (index, id) in order.indexed)
      if (chosen.contains(id)) index,
  ];
  if (indices.isEmpty) return next;
  if (offset < 0 && indices.first == 0) return next;
  if (offset > 0 && indices.last == order.length - 1) return next;
  final walk = offset < 0 ? indices : indices.reversed;
  for (final index in walk) {
    final target = index + offset.sign;
    final id = next.removeAt(index);
    next.insert(target, id);
  }
  return next;
}

List<String> movedTo(List<String> order, Set<String> chosen, int position) {
  final moving = [
    for (final id in order)
      if (chosen.contains(id)) id,
  ];
  final rest = [
    for (final id in order)
      if (!chosen.contains(id)) id,
  ];
  final at = (position - 1).clamp(0, rest.length);
  return [...rest.sublist(0, at), ...moving, ...rest.sublist(at)];
}

int? positionFrom(String text, int pageCount) {
  final value = int.tryParse(text.trim());
  if (value == null || value < 1 || value > pageCount) return null;
  return value;
}
