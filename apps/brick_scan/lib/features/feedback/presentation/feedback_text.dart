import 'package:brick_scan/features/feedback/domain/feedback_draft.dart';
import 'package:brick_scan/features/feedback/domain/feedback_failure.dart';
import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension FeedbackText on AppLocalizations {
  String feedbackKindName(FeedbackKind kind) => switch (kind) {
    FeedbackKind.problem => feedbackKindProblem,
    FeedbackKind.idea => feedbackKindIdea,
    FeedbackKind.review => feedbackKindReview,
  };

  String feedbackAreaName(FeedbackArea area) => switch (area) {
    FeedbackArea.scanning => feedbackAreaScanning,
    FeedbackArea.idCard => feedbackAreaIdCard,
    FeedbackArea.editing => feedbackAreaEditing,
    FeedbackArea.sign => feedbackAreaSign,
    FeedbackArea.text => feedbackAreaText,
    FeedbackArea.export => feedbackAreaExport,
    FeedbackArea.library => feedbackAreaLibrary,
    FeedbackArea.import => feedbackAreaImport,
    FeedbackArea.tools => feedbackAreaTools,
    FeedbackArea.settings => feedbackAreaSettings,
    FeedbackArea.other => feedbackAreaOther,
  };

  String feedbackHintFor(FeedbackKind kind) => switch (kind) {
    FeedbackKind.problem => feedbackHintProblem,
    FeedbackKind.idea => feedbackHintIdea,
    FeedbackKind.review => feedbackHintReview,
  };

  String feedbackFailureText(FeedbackFailure failure) => switch (failure) {
    FeedbackNotShared() => feedbackFailureNotShared,
    FeedbackPictureUnreadable() => feedbackFailurePicture,
    FeedbackPicturesFull() => feedbackFailureFull(maxFeedbackPictures),
    FeedbackPageNotOpened() => feedbackFailurePage,
  };

  String feedbackShapeName(MarkShape shape) => switch (shape) {
    MarkShape.box => feedbackMarkBox,
    MarkShape.arrow => feedbackMarkArrow,
    MarkShape.highlight => feedbackMarkHighlight,
  };

  String feedbackInkName(MarkInk ink) => switch (ink) {
    MarkInk.red => feedbackInkRed,
    MarkInk.amber => feedbackInkAmber,
    MarkInk.blue => feedbackInkBlue,
  };

  String feedbackDeviceText(DeviceDetails device) => [
    if (device.appVersion.isNotEmpty)
      feedbackDeviceApp(device.appVersion, device.appBuild),
    feedbackDeviceSystem(device.platform, device.osVersion),
    feedbackDeviceLanguage(device.locale),
    feedbackDeviceTextSize(device.textScale.toStringAsFixed(2)),
  ].join('\n');

  String feedbackSubjectFor(FeedbackDraft draft) =>
      feedbackSubject(feedbackKindName(draft.kind));

  String feedbackIssueTitleFor(FeedbackDraft draft) => feedbackIssueTitle(
    feedbackKindName(draft.kind),
    feedbackAreaName(draft.area ?? FeedbackArea.other),
  );

  String feedbackMessage(FeedbackDraft draft, {required int pictures}) {
    final area = draft.area;
    final device = draft.device;
    final expected = draft.expected.trim();
    return [
      feedbackMessageHeading,
      feedbackMessageKind(feedbackKindName(draft.kind)),
      if (area != null) feedbackMessageArea(feedbackAreaName(area)),
      if (draft.rated) feedbackMessageRating(draft.rating, maxFeedbackRating),
      '',
      switch (draft.kind) {
        FeedbackKind.problem => feedbackMessageProblem,
        FeedbackKind.idea => feedbackMessageIdea,
        FeedbackKind.review => feedbackMessageReview,
      },
      draft.description.trim(),
      if (draft.asksExpected && expected.isNotEmpty) ...[
        '',
        feedbackMessageExpected,
        expected,
      ],
      if (pictures > 0) ...['', feedbackMessagePictures(pictures)],
      if (device != null) ...[
        '',
        feedbackMessageDevice,
        feedbackDeviceText(device),
      ],
    ].join('\n');
  }
}
