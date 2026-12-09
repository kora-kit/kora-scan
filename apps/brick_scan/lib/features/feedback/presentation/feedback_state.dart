import 'package:brick_scan/features/feedback/domain/feedback_draft.dart';
import 'package:brick_scan/features/feedback/domain/feedback_failure.dart';
import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'feedback_state.freezed.dart';

@freezed
abstract class FeedbackState with _$FeedbackState {
  const factory({
    @Default(FeedbackDraft()) FeedbackDraft draft,
    @Default([]) List<FeedbackPicture> pictures,
    @Default(false) bool checked,
    @Default(false) bool adding,
    @Default(false) bool sending,
    @Default(false) bool sent,
    FeedbackFailure? failure,
  }) = _FeedbackState;
}

extension FeedbackStateChoices on FeedbackState {
  bool get busy => adding || sending;

  bool get canAddPicture => !busy && pictures.length < maxFeedbackPictures;

  bool get unsent => !sent && (draft.started || pictures.isNotEmpty);

  FeedbackPicture? picture(String id) {
    for (final picture in pictures) {
      if (picture.id == id) return picture;
    }
    return null;
  }
}
