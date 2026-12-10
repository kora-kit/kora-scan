import 'package:freezed_annotation/freezed_annotation.dart';

part 'feedback_draft.freezed.dart';

enum FeedbackKind { problem, idea, review }

enum FeedbackArea {
  scanning,
  idCard,
  editing,
  sign,
  text,
  export,
  library,
  import,
  tools,
  settings,
  other,
}

const maxFeedbackCharacters = 2000;
const maxExpectedCharacters = 600;
const maxFeedbackPictures = 3;
const maxFeedbackRating = 5;
const maxDeviceFactCharacters = 120;

@freezed
abstract class DeviceDetails with _$DeviceDetails {
  const factory({
    required String appVersion,
    required String appBuild,
    required String platform,
    required String osVersion,
    required String locale,
    required double textScale,
  }) = _DeviceDetails;
}

@freezed
abstract class FeedbackDraft with _$FeedbackDraft {
  const factory({
    @Default(FeedbackKind.problem) FeedbackKind kind,
    FeedbackArea? area,
    @Default(0) int rating,
    @Default('') String description,
    @Default('') String expected,
    DeviceDetails? device,
  }) = _FeedbackDraft;
}

extension FeedbackDraftRules on FeedbackDraft {
  bool get descriptionMissing => description.trim().isEmpty;

  bool get areaMissing => area == null;

  bool get complete => !descriptionMissing && !areaMissing;

  bool get asksExpected => kind == FeedbackKind.problem;

  bool get rated => kind == FeedbackKind.review && rating > 0;

  bool get started =>
      description.trim().isNotEmpty ||
      expected.trim().isNotEmpty ||
      rating > 0 ||
      area != null;
}

String boundedText(String text, int most) {
  if (text.length <= most) return text;
  final cut = text.substring(0, most);
  final last = cut.codeUnitAt(most - 1);
  return last >= 0xD800 && last <= 0xDBFF ? cut.substring(0, most - 1) : cut;
}
