import 'dart:async';

import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/feedback/data/feedback_providers.dart';
import 'package:brick_scan/features/feedback/domain/feedback_draft.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_choices.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_controller.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_device.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_pictures.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_preview_sheet.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_text.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_words.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _description = TextEditingController();
  final _expected = TextEditingController();
  FeedbackRoute _route = FeedbackRoute.share;

  @override
  void dispose() {
    _description.dispose();
    _expected.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.settings);
    }
  }

  Future<void> _leave() async {
    final feedback = ref.read(feedbackControllerProvider);
    if (feedback.sending) return;
    if (feedback.unsent) {
      final l10n = AppLocalizations.of(context);
      final discard = await BrickConfirmSheet.show(
        context: context,
        title: l10n.feedbackDiscardTitle,
        message: l10n.feedbackDiscardMessage,
        confirmLabel: l10n.feedbackDiscard,
        cancelLabel: l10n.feedbackKeepEditing,
      );
      if (!discard || !mounted) return;
    }
    _close();
  }

  Future<void> _check() async {
    final controller = ref.read(feedbackControllerProvider.notifier);
    if (!controller.check()) return;
    final l10n = AppLocalizations.of(context);
    final feedback = ref.read(feedbackControllerProvider);
    final draft = feedback.draft;
    final channels = ref.read(feedbackChannelsProvider);
    final text = l10n.feedbackMessage(
      draft,
      pictures: feedback.pictures.length,
    );
    final route = await FeedbackPreviewSheet.show(
      context,
      text: text,
      channels: channels,
      pictures: feedback.pictures,
    );
    if (route == null || !mounted) return;
    _route = route;
    switch (route) {
      case FeedbackRoute.share:
        await controller.send(
          subject: l10n.feedbackSubjectFor(draft),
          text: text,
        );
      case FeedbackRoute.issue:
        final page = channels.issuePage(
          label: draft.kind.name,
          title: l10n.feedbackIssueTitleFor(draft),
        );
        if (page != null) await controller.openIssue(page: page, text: text);
    }
  }

  void _finished() {
    final l10n = AppLocalizations.of(context);
    BrickToast.show(
      context,
      message: _route == FeedbackRoute.issue
          ? l10n.feedbackIssueSent
          : l10n.feedbackSent,
      tone: BrickTone.success,
      live: true,
    );
    _close();
  }

  String? _problem(AppLocalizations l10n, FeedbackState feedback) {
    final failure = feedback.failure;
    if (failure != null) return l10n.feedbackFailureText(failure);
    if (!feedback.checked) return null;
    if (feedback.draft.areaMissing) return l10n.feedbackAreaMissing;
    if (feedback.draft.descriptionMissing) {
      return l10n.feedbackDescriptionMissing;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    ref.listen(feedbackControllerProvider.select((state) => state.sent), (
      previous,
      sent,
    ) {
      if (sent && previous != true) _finished();
    });
    final feedback = ref.watch(feedbackControllerProvider);
    final problem = _problem(l10n, feedback);
    return PopScope(
      canPop: !feedback.unsent && !feedback.sending,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: BrickScaffold(
        title: l10n.feedbackTitle,
        banner: problem == null
            ? null
            : BrickStatusBanner(
                message: problem,
                tone: BrickTone.danger,
                icon: Icons.error_outline,
              ),
        primaryAction: BrickButton(
          label: l10n.feedbackCheck,
          icon: Icons.fact_check_outlined,
          expand: true,
          loading: feedback.sending,
          onPressed: feedback.busy ? null : _check,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: tokens.spacing.md),
                child: Text(
                  l10n.feedbackLead,
                  style: tokens.typography.callout.copyWith(
                    color: tokens.colors.muted,
                  ),
                ),
              ),
              const FeedbackKindChoice(),
              const FeedbackAreaChoice(),
              FeedbackWords(description: _description, expected: _expected),
              const FeedbackPictures(),
              const FeedbackDevice(),
            ],
          ),
        ),
      ),
    );
  }
}
