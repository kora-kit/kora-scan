import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/feedback/domain/feedback_draft.dart';
import 'package:kora_scan/features/feedback/domain/feedback_picture.dart';
import 'package:kora_scan/features/feedback/presentation/feedback_controller.dart';
import 'package:kora_scan/features/feedback/presentation/feedback_picture_view.dart';
import 'package:kora_scan/features/feedback/presentation/feedback_section.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class FeedbackPictures extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final feedback = ref.watch(feedbackControllerProvider);
    final controller = ref.read(feedbackControllerProvider.notifier);
    return FeedbackSection(
      title: l10n.feedbackPicturesLabel,
      detail: l10n.feedbackPicturesDetail(maxFeedbackPictures),
      action: KoraIconButton(
        icon: Icons.add_photo_alternate_outlined,
        label: l10n.feedbackAddPicture,
        badge: feedback.pictures.isEmpty
            ? null
            : l10n.feedbackPicturesCount(
                feedback.pictures.length,
                maxFeedbackPictures,
              ),
        onPressed: feedback.canAddPicture ? controller.addPictures : null,
      ),
      child: Wrap(
        spacing: spacing.md,
        runSpacing: spacing.sm,
        children: [
          for (final (index, picture) in feedback.pictures.indexed)
            _PictureTile(
              picture: picture,
              number: index + 1,
              enabled: !feedback.sending,
            ),
        ],
      ),
    );
  }
}

class _PictureTile extends ConsumerWidget {
  const new({
    required this.picture,
    required this.number,
    required this.enabled,
  });

  final FeedbackPicture picture;
  final int number;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    void open() => context.push(AppRoutes.feedbackMarkLocation(picture.id));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          image: true,
          child: KoraPressable(
            onTap: enabled ? open : null,
            semanticLabel: l10n.feedbackPictureLabel(number),
            borderRadius: tokens.radius.small,
            child: ExcludeSemantics(
              child: FeedbackPictureView(
                picture: picture,
                height: tokens.spacing.gridTile,
              ),
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            KoraIconButton(
              icon: Icons.draw_outlined,
              label: l10n.feedbackMarkPicture(number),
              onPressed: enabled ? open : null,
            ),
            KoraIconButton(
              icon: Icons.close_rounded,
              label: l10n.feedbackRemovePicture(number),
              onPressed: enabled
                  ? () => ref
                        .read(feedbackControllerProvider.notifier)
                        .removePicture(picture.id)
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}
