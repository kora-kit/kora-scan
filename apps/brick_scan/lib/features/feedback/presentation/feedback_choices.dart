import 'package:brick_scan/features/feedback/domain/feedback_draft.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_controller.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_section.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const Map<FeedbackKind, IconData> _kindIcons = {
  FeedbackKind.problem: Icons.bug_report_outlined,
  FeedbackKind.idea: Icons.lightbulb_outline,
  FeedbackKind.review: Icons.star_outline_rounded,
};

class FeedbackKindChoice extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final feedback = ref.watch(feedbackControllerProvider);
    final controller = ref.read(feedbackControllerProvider.notifier);
    final draft = feedback.draft;
    return FeedbackSection(
      title: l10n.feedbackKindLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            container: true,
            label: l10n.feedbackKindLabel,
            child: Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              children: [
                for (final kind in FeedbackKind.values)
                  BrickChip(
                    label: l10n.feedbackKindName(kind),
                    icon: _kindIcons[kind],
                    selected: draft.kind == kind,
                    onTap: feedback.sending
                        ? null
                        : () => controller.setKind(kind),
                  ),
              ],
            ),
          ),
          if (draft.kind == FeedbackKind.review) ...[
            SizedBox(height: spacing.sm),
            Text(
              l10n.feedbackRatingLabel,
              style: context.brick.typography.footnote.copyWith(
                color: context.brick.colors.muted,
              ),
            ),
            BrickRating(
              value: draft.rating,
              semanticLabel: l10n.feedbackRatingLabel,
              semanticValue: (value) =>
                  l10n.feedbackRatingValue(value, maxFeedbackRating),
              onChanged: feedback.sending ? null : controller.setRating,
            ),
          ],
        ],
      ),
    );
  }
}

class FeedbackAreaChoice extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final feedback = ref.watch(feedbackControllerProvider);
    final controller = ref.read(feedbackControllerProvider.notifier);
    return FeedbackSection(
      title: l10n.feedbackAreaLabel,
      error: feedback.checked && feedback.draft.areaMissing
          ? l10n.feedbackAreaMissing
          : null,
      child: Semantics(
        container: true,
        label: l10n.feedbackAreaLabel,
        child: Wrap(
          spacing: spacing.xs,
          runSpacing: spacing.xs,
          children: [
            for (final area in FeedbackArea.values)
              BrickChip(
                label: l10n.feedbackAreaName(area),
                selected: feedback.draft.area == area,
                onTap: feedback.sending ? null : () => controller.setArea(area),
              ),
          ],
        ),
      ),
    );
  }
}
