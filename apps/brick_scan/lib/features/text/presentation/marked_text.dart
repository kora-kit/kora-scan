import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class MarkedText extends StatelessWidget {
  const new({required this.text, required this.marks, super.key});

  final String text;
  final List<MarkedRange> marks;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final plain = tokens.typography.body.copyWith(color: tokens.colors.muted);
    final marked = tokens.typography.label.copyWith(
      color: tokens.colors.onSurface,
      decoration: TextDecoration.underline,
    );
    final spans = <TextSpan>[];
    var at = 0;
    for (final mark in marks) {
      final start = mark.start.clamp(at, text.length);
      final end = (mark.start + mark.length).clamp(start, text.length);
      if (start > at) {
        spans.add(TextSpan(text: text.substring(at, start), style: plain));
      }
      if (end > start) {
        spans.add(TextSpan(text: text.substring(start, end), style: marked));
      }
      at = end;
    }
    if (at < text.length) {
      spans.add(TextSpan(text: text.substring(at), style: plain));
    }
    return Text.rich(TextSpan(children: spans));
  }
}
