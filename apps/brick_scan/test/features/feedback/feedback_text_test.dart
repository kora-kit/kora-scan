import 'package:brick_scan/features/feedback/domain/feedback_draft.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_text.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

final _l10n = AppLocalizationsEn();

const _device = DeviceDetails(
  appVersion: '1.0.0',
  appBuild: '1',
  platform: 'testos',
  osVersion: '1.2.3',
  locale: 'en-GB',
  textScale: 1.3,
);

void main() {
  test('a problem carries what happened and what was expected', () {
    final text = _l10n.feedbackMessage(
      const FeedbackDraft(
        area: FeedbackArea.scanning,
        rating: 4,
        description: '  The outline jumps  ',
        expected: 'A steady outline',
      ),
      pictures: 0,
    );
    expect(
      text,
      'Brick Scan feedback\n'
      'Kind: Problem\n'
      'About: Scanning\n'
      '\n'
      'What happened:\n'
      'The outline jumps\n'
      '\n'
      'What I expected:\n'
      'A steady outline',
    );
  });

  test('an idea leaves out the expectation and the rating', () {
    final text = _l10n.feedbackMessage(
      const FeedbackDraft(
        kind: FeedbackKind.idea,
        area: FeedbackArea.tools,
        rating: 5,
        description: 'Stamps with dates',
        expected: 'left over from a problem',
      ),
      pictures: 2,
    );
    expect(
      text,
      'Brick Scan feedback\n'
      'Kind: Idea\n'
      'About: Tools\n'
      '\n'
      'The idea:\n'
      'Stamps with dates\n'
      '\n'
      '2 pictures attached',
    );
  });

  test('a review carries its rating only when one was given', () {
    const review = FeedbackDraft(
      kind: FeedbackKind.review,
      area: FeedbackArea.other,
      description: 'Calm and quick',
    );
    expect(
      _l10n.feedbackMessage(review.copyWith(rating: 4), pictures: 1),
      'Brick Scan feedback\n'
      'Kind: Review\n'
      'About: Something else\n'
      'Rating: 4 of 5\n'
      '\n'
      'The review:\n'
      'Calm and quick\n'
      '\n'
      '1 picture attached',
    );
    expect(
      _l10n.feedbackMessage(review, pictures: 0),
      isNot(contains('Rating')),
    );
  });

  test('device details appear only when included, as their exact text', () {
    const draft = FeedbackDraft(
      area: FeedbackArea.export,
      description: 'Share fails',
    );
    final without = _l10n.feedbackMessage(draft, pictures: 0);
    final included = _l10n.feedbackMessage(
      draft.copyWith(device: _device),
      pictures: 0,
    );
    final details = _l10n.feedbackDeviceText(_device);
    expect(
      details,
      'App: 1.0.0 (1)\n'
      'System: testos 1.2.3\n'
      'Language: en-GB\n'
      'Text size: 1.30x',
    );
    expect(without, isNot(contains('testos')));
    expect(included, '$without\n\n${_l10n.feedbackMessageDevice}\n$details');
  });
}
