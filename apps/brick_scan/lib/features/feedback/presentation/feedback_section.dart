import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class FeedbackSection extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    this.detail,
    this.error,
    this.action,
    super.key,
  });

  final String title;
  final Widget child;
  final String? detail;
  final String? error;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final detail = this.detail;
    final error = this.error;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: tokens.typography.heading),
                ),
              ),
              ?action,
            ],
          ),
          if (detail != null)
            Text(
              detail,
              style: tokens.typography.footnote.copyWith(
                color: tokens.colors.muted,
              ),
            ),
          SizedBox(height: tokens.spacing.sm),
          child,
          if (error != null)
            Padding(
              padding: EdgeInsets.only(top: tokens.spacing.xs),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: tokens.typography.footnote.copyWith(
                    color: tokens.colors.danger,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
