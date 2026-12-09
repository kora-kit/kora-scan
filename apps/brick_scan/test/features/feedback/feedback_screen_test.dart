import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/feedback/data/memory_picture_workshop.dart';
import 'package:brick_scan/features/feedback/domain/feedback_channels.dart';
import 'package:brick_scan/features/feedback/domain/feedback_draft.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_text.dart';
import 'package:brick_scan/features/feedback/presentation/picture_mark_canvas.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'feedback_harness.dart';

final AppLocalizationsEn _l10n = feedbackL10n;

const _device = DeviceDetails(
  appVersion: '1.0.0',
  appBuild: '1',
  platform: 'testos',
  osVersion: '1.2.3',
  locale: 'en',
  textScale: 1,
);

Finder _button(String label) => find.byWidgetPredicate(
  (widget) => widget is BrickIconButton && widget.label == label,
);

void main() {
  testWidgets('nothing is sent without an area and a description', (
    tester,
  ) async {
    final fakes = await pumpFeedback(tester);
    expect(find.text(_l10n.feedbackAreaMissing), findsNothing);
    await openPreview(tester);
    expect(find.text(_l10n.feedbackAreaMissing), findsWidgets);
    expect(find.text(_l10n.feedbackDescriptionMissing), findsOneWidget);
    expect(find.text(_l10n.feedbackPreviewTitle), findsNothing);
    await chooseArea(tester, FeedbackArea.sign);
    await describe(tester, '   ');
    await openPreview(tester);
    expect(find.text(_l10n.feedbackDescriptionMissing), findsWidgets);
    expect(find.text(_l10n.feedbackPreviewTitle), findsNothing);
    expect(fakes.outbox.shared, isEmpty);
  });

  testWidgets('the preview shows the message that the share sheet receives', (
    tester,
  ) async {
    final fakes = await pumpFeedback(tester);
    await chooseArea(tester, FeedbackArea.scanning);
    await describe(tester, 'The outline jumps');
    await openPreview(tester);
    final message = _l10n.feedbackMessage(
      const FeedbackDraft(
        area: FeedbackArea.scanning,
        description: 'The outline jumps',
      ),
      pictures: 0,
    );
    expect(find.text(message), findsOneWidget);
    expect(find.text(_l10n.feedbackIssue), findsNothing);
    await sendFromPreview(tester);
    expect(fakes.outbox.shared.single.text, message);
    expect(
      fakes.outbox.shared.single.subject,
      _l10n.feedbackSubject(_l10n.feedbackKindProblem),
    );
    expect(fakes.outbox.shared.single.pictures, isEmpty);
    expect(find.text(_l10n.feedbackSent), findsOneWidget);
    await settleToast(tester);
    expect(find.text(settingsStub), findsOneWidget);
    expect(find.text(_l10n.feedbackCheck), findsNothing);
  });

  testWidgets('a review can carry a rating and has no expectation field', (
    tester,
  ) async {
    final fakes = await pumpFeedback(tester);
    expect(find.text(_l10n.feedbackExpectedLabel), findsOneWidget);
    await tapVisible(tester, find.text(_l10n.feedbackKindReview));
    expect(find.text(_l10n.feedbackExpectedLabel), findsNothing);
    expect(find.text(_l10n.feedbackHintReview), findsOneWidget);
    final rating = tester.widget<BrickRating>(find.byType(BrickRating));
    rating.onChanged!(4);
    await chooseArea(tester, FeedbackArea.other);
    await describe(tester, 'Calm and quick');
    await openPreview(tester);
    await sendFromPreview(tester);
    expect(
      fakes.outbox.shared.single.text,
      contains(_l10n.feedbackMessageRating(4, maxFeedbackRating)),
    );
    await settleToast(tester);
  });

  testWidgets('device details are sent only when switched on, as shown', (
    tester,
  ) async {
    final fakes = await pumpFeedback(tester);
    final details = _l10n.feedbackDeviceText(_device);
    await chooseArea(tester, FeedbackArea.export);
    await describe(tester, 'Share fails');
    expect(find.text(details), findsNothing);
    await tapVisible(tester, find.text(_l10n.feedbackDeviceTitle));
    expect(find.text(details), findsOneWidget);
    expect(find.text(_l10n.feedbackDeviceOn), findsOneWidget);
    await openPreview(tester);
    await sendFromPreview(tester);
    expect(
      fakes.outbox.shared.single.text,
      endsWith('${_l10n.feedbackMessageDevice}\n$details'),
    );
    await settleToast(tester);
  });

  testWidgets('without the switch no device detail leaves', (tester) async {
    final fakes = await pumpFeedback(tester);
    await chooseArea(tester, FeedbackArea.export);
    await describe(tester, 'Share fails');
    await tapVisible(tester, find.text(_l10n.feedbackDeviceTitle));
    await tapVisible(tester, find.text(_l10n.feedbackDeviceTitle));
    expect(find.text(_l10n.feedbackDeviceOff), findsOneWidget);
    await openPreview(tester);
    await sendFromPreview(tester);
    final text = fakes.outbox.shared.single.text;
    expect(text, isNot(contains(_l10n.feedbackMessageDevice)));
    expect(text, isNot(contains('testos')));
    await settleToast(tester);
  });

  testWidgets('pictures are limited, removable and sent as files', (
    tester,
  ) async {
    final fakes = await pumpFeedback(tester);
    fakes.pictures.paths = ['/a.png', '/b.png', '/c.png', '/d.png'];
    await tapVisible(tester, _button(_l10n.feedbackAddPicture));
    expect(fakes.workshop.opened, ['/a.png', '/b.png', '/c.png']);
    expect(fakes.pictures.discarded, 1);
    expect(
      find.text(_l10n.feedbackFailureFull(maxFeedbackPictures)),
      findsOneWidget,
    );
    expect(_button(_l10n.feedbackRemovePicture(3)), findsOneWidget);
    expect(
      tester
          .widget<BrickIconButton>(_button(_l10n.feedbackAddPicture))
          .onPressed,
      isNull,
    );
    await tapVisible(tester, _button(_l10n.feedbackRemovePicture(1)));
    expect(_button(_l10n.feedbackRemovePicture(3)), findsNothing);
    expect(_button(_l10n.feedbackRemovePicture(2)), findsOneWidget);
    await chooseArea(tester, FeedbackArea.library);
    await describe(tester, 'Folders overlap');
    await openPreview(tester);
    await sendFromPreview(tester);
    final shared = fakes.outbox.shared.single;
    expect(shared.pictures, hasLength(2));
    expect(shared.text, contains(_l10n.feedbackMessagePictures(2)));
    await settleToast(tester);
  });

  testWidgets('a picture that cannot be read is refused with a message', (
    tester,
  ) async {
    final fakes = await pumpFeedback(tester);
    fakes.workshop.unreadable = {'/broken.png'};
    fakes.pictures.paths = ['/broken.png'];
    await tapVisible(tester, _button(_l10n.feedbackAddPicture));
    expect(find.text(_l10n.feedbackFailurePicture), findsOneWidget);
    expect(_button(_l10n.feedbackRemovePicture(1)), findsNothing);
  });

  testWidgets('marks drawn on a picture are undone, cleared and sent', (
    tester,
  ) async {
    final fakes = await pumpFeedback(tester);
    fakes.pictures.paths = ['/a.png'];
    await tapVisible(tester, _button(_l10n.feedbackAddPicture));
    await tapVisible(tester, _button(_l10n.feedbackMarkPicture(1)));
    expect(find.textContaining(_l10n.feedbackMarkCount(0)), findsOneWidget);
    final canvas = find.byType(PictureMarkCanvas);
    await tester.drag(canvas, const Offset(60, 40));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.feedbackMarkArrow));
    await tester.pumpAndSettle();
    await tester.drag(canvas, const Offset(-50, 30));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.feedbackMarkHighlight));
    await tester.tap(find.text(_l10n.feedbackInkBlue));
    await tester.pumpAndSettle();
    await tester.drag(canvas, const Offset(40, -30));
    await tester.pumpAndSettle();
    expect(find.textContaining(_l10n.feedbackMarkCount(3)), findsOneWidget);
    await tester.tap(_button(_l10n.feedbackMarkUndo));
    await tester.pumpAndSettle();
    expect(find.textContaining(_l10n.feedbackMarkCount(2)), findsOneWidget);
    await tester.tap(_button(_l10n.feedbackMarkClear));
    await tester.pumpAndSettle();
    expect(find.textContaining(_l10n.feedbackMarkCount(0)), findsOneWidget);
    await tester.drag(canvas, const Offset(60, 40));
    await tester.pumpAndSettle();
    await tester.tap(_button(_l10n.feedbackMarkDone));
    await tester.pumpAndSettle();
    await chooseArea(tester, FeedbackArea.editing);
    await describe(tester, 'This slider');
    await openPreview(tester);
    await sendFromPreview(tester);
    expect(fakes.workshop.burned.single.marks, hasLength(1));
    expect(fakes.outbox.shared.single.pictures.single, isNot(onePixelPng));
    await settleToast(tester);
  });

  testWidgets('a share sheet that fails says so and keeps the feedback', (
    tester,
  ) async {
    final fakes = await pumpFeedback(tester);
    fakes.outbox.fails = true;
    await chooseArea(tester, FeedbackArea.text);
    await describe(tester, 'Words are missed');
    await openPreview(tester);
    await sendFromPreview(tester);
    expect(find.text(_l10n.feedbackFailureNotShared), findsOneWidget);
    expect(find.text('Words are missed'), findsOneWidget);
    expect(find.text(_l10n.feedbackSent), findsNothing);
  });

  testWidgets('closing the share sheet without sending keeps the feedback', (
    tester,
  ) async {
    final fakes = await pumpFeedback(tester);
    fakes.outbox.outcome = ShareOutcome.dismissed;
    await chooseArea(tester, FeedbackArea.text);
    await describe(tester, 'Words are missed');
    await openPreview(tester);
    await sendFromPreview(tester);
    expect(find.text('Words are missed'), findsOneWidget);
    expect(find.text(_l10n.feedbackSent), findsNothing);
    expect(find.text(settingsStub), findsNothing);
  });

  testWidgets('the project page option opens a link without the message', (
    tester,
  ) async {
    final fakes = await pumpFeedback(
      tester,
      channels: const FeedbackChannels(
        repositoryUrl: 'https://code.example/brick/scan',
      ),
    );
    await tapVisible(tester, find.text(_l10n.feedbackKindIdea));
    await chooseArea(tester, FeedbackArea.tools);
    await describe(tester, 'Stamps with dates');
    await tapVisible(tester, find.text(_l10n.feedbackDeviceTitle));
    await openPreview(tester);
    expect(find.text(_l10n.feedbackIssueHint), findsOneWidget);
    await tester.tap(find.text(_l10n.feedbackIssue));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final page = fakes.outbox.pages.single;
    expect(page.queryParameters, {
      'title': _l10n.feedbackIssueTitle(
        _l10n.feedbackKindIdea,
        _l10n.feedbackAreaTools,
      ),
      'labels': 'idea',
    });
    expect('$page', isNot(contains('Stamps')));
    expect('$page', isNot(contains('testos')));
    expect(fakes.outbox.copied.single, contains('Stamps with dates'));
    expect(fakes.outbox.shared, isEmpty);
    expect(find.text(_l10n.feedbackIssueSent), findsOneWidget);
    await settleToast(tester);
    expect(find.text(settingsStub), findsOneWidget);
  });

  testWidgets('leaving with unsent words asks before discarding them', (
    tester,
  ) async {
    await pumpFeedback(tester);
    await describe(tester, 'Half a thought');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(_l10n.feedbackDiscardTitle), findsOneWidget);
    await tester.tap(find.text(_l10n.feedbackKeepEditing));
    await tester.pumpAndSettle();
    expect(find.text('Half a thought'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.feedbackDiscard));
    await tester.pumpAndSettle();
    expect(find.text(settingsStub), findsOneWidget);
    expect(find.text('Half a thought'), findsNothing);
  });

  testWidgets('an untouched form closes without asking', (tester) async {
    await pumpFeedback(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(_l10n.feedbackDiscardTitle), findsNothing);
    expect(find.text(settingsStub), findsOneWidget);
  });

  testWidgets('fits at double text size in the dark, right to left', (
    tester,
  ) async {
    final fakes = await pumpFeedback(
      tester,
      stressed: true,
      channels: const FeedbackChannels(
        repositoryUrl: 'https://code.example/brick/scan',
        contactAddress: 'feedback@code.example',
      ),
    );
    fakes.pictures.paths = ['/a.png', '/b.png', '/c.png'];
    await tapVisible(tester, _button(_l10n.feedbackAddPicture));
    await tapVisible(tester, find.text(_l10n.feedbackKindReview));
    await tapVisible(tester, find.text(_l10n.feedbackDeviceTitle));
    await openPreview(tester);
    expect(find.text(_l10n.feedbackAreaMissing), findsWidgets);
    await chooseArea(tester, FeedbackArea.library);
    await describe(tester, 'Folders overlap ' * 20);
    await tapVisible(tester, _button(_l10n.feedbackMarkPicture(2)));
    await tester.drag(find.byType(PictureMarkCanvas), const Offset(30, 20));
    await tester.pumpAndSettle();
    expect(find.textContaining(_l10n.feedbackMarkCount(1)), findsOneWidget);
    await tester.tap(_button(_l10n.feedbackMarkDone));
    await tester.pumpAndSettle();
    await openPreview(tester);
    expect(find.text(_l10n.feedbackIssue), findsOneWidget);
    expect(
      find.text(_l10n.feedbackContactHint('feedback@code.example')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('every control on the form has a 48 pixel target', (
    tester,
  ) async {
    final fakes = await pumpFeedback(tester);
    fakes.pictures.paths = ['/a.png'];
    await tapVisible(tester, _button(_l10n.feedbackAddPicture));
    final handle = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
