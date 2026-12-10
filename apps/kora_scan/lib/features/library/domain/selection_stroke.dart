import 'dart:math';

Set<String> strokeSelection({
  required Set<String> base,
  required List<String> order,
  required String from,
  required String to,
  required bool adding,
}) {
  final start = order.indexOf(from);
  final end = order.indexOf(to);
  if (start < 0 || end < 0) return base;
  final swept = order.sublist(min(start, end), max(start, end) + 1).toSet();
  return adding ? {...base, ...swept} : base.difference(swept);
}
