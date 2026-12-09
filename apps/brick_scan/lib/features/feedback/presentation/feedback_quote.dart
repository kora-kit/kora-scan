import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class FeedbackQuote extends StatelessWidget {
  const new({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.surfaceContainer,
        borderRadius: tokens.radius.control,
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.md),
        child: Text(
          text,
          style: tokens.typography.footnote.copyWith(
            color: tokens.colors.onSurface,
          ),
        ),
      ),
    );
  }
}
