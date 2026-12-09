import 'package:brick_scan/features/feedback/domain/feedback_channels.dart';
import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_picture_view.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_quote.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

enum FeedbackRoute { share, issue }

class FeedbackPreviewSheet extends StatelessWidget {
  const new({
    required this.text,
    required this.channels,
    required this.pictures,
    super.key,
  });

  final String text;
  final FeedbackChannels channels;
  final List<FeedbackPicture> pictures;

  static Future<FeedbackRoute?> show(
    BuildContext context, {
    required String text,
    required FeedbackChannels channels,
    required List<FeedbackPicture> pictures,
  }) {
    final l10n = AppLocalizations.of(context);
    return BrickBottomSheet.show<FeedbackRoute>(
      context: context,
      title: l10n.feedbackPreviewTitle,
      closeLabel: l10n.feedbackPreviewClose,
      builder: (_) => FeedbackPreviewSheet(
        text: text,
        channels: channels,
        pictures: pictures,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final note = tokens.typography.footnote.copyWith(
      color: tokens.colors.muted,
    );
    final address = channels.contactAddress.trim();
    final navigator = Navigator.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FeedbackQuote(text: text),
        if (pictures.isNotEmpty) ...[
          SizedBox(height: spacing.sm),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              for (final picture in pictures)
                ExcludeSemantics(
                  child: FeedbackPictureView(
                    picture: picture,
                    height: spacing.xxxl,
                  ),
                ),
            ],
          ),
        ],
        SizedBox(height: spacing.md),
        Text(l10n.feedbackSendHint, style: note),
        if (address.isNotEmpty)
          Text(l10n.feedbackContactHint(address), style: note),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.feedbackSend,
          icon: Icons.ios_share_rounded,
          expand: true,
          onPressed: () => navigator.pop(FeedbackRoute.share),
        ),
        if (channels.takesIssues) ...[
          SizedBox(height: spacing.sm),
          BrickButton(
            label: l10n.feedbackIssue,
            icon: Icons.open_in_new_rounded,
            variant: BrickButtonVariant.secondary,
            expand: true,
            onPressed: () => navigator.pop(FeedbackRoute.issue),
          ),
          SizedBox(height: spacing.xs),
          Text(l10n.feedbackIssueHint, style: note),
        ],
      ],
    );
  }
}
