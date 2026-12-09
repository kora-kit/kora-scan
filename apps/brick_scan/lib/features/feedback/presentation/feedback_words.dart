import 'package:brick_scan/features/feedback/domain/feedback_draft.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_controller.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _descriptionLines = 5;
const _expectedLines = 3;

class FeedbackWords extends ConsumerWidget {
  const new({required this.description, required this.expected, super.key});

  final TextEditingController description;
  final TextEditingController expected;

  String _bounded(TextEditingController field, int most) {
    final bounded = boundedText(field.text, most);
    if (bounded != field.text) {
      field.value = TextEditingValue(
        text: bounded,
        selection: TextSelection.collapsed(offset: bounded.length),
      );
    }
    return bounded;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final feedback = ref.watch(feedbackControllerProvider);
    final controller = ref.read(feedbackControllerProvider.notifier);
    final draft = feedback.draft;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrickInput(
            label: l10n.feedbackDescriptionLabel,
            controller: description,
            hint: l10n.feedbackHintFor(draft.kind),
            maxLines: _descriptionLines,
            keyboardType: TextInputType.multiline,
            enabled: !feedback.sending,
            errorText: feedback.checked && draft.descriptionMissing
                ? l10n.feedbackDescriptionMissing
                : null,
            onChanged: (_) => controller.setDescription(
              _bounded(description, maxFeedbackCharacters),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.xs),
            child: Text(
              l10n.feedbackCharacters(
                draft.description.length,
                maxFeedbackCharacters,
              ),
              textAlign: TextAlign.end,
              style: tokens.typography.caption.copyWith(
                color: tokens.colors.muted,
              ),
            ),
          ),
          if (draft.asksExpected) ...[
            SizedBox(height: tokens.spacing.sm),
            BrickInput(
              label: l10n.feedbackExpectedLabel,
              controller: expected,
              hint: l10n.feedbackExpectedHint,
              maxLines: _expectedLines,
              keyboardType: TextInputType.multiline,
              enabled: !feedback.sending,
              onChanged: (_) => controller.setExpected(
                _bounded(expected, maxExpectedCharacters),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
