import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/domain/signature_photo.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'signature_photo_state.freezed.dart';

const double defaultLiftStrength = 0.5;

enum PhotoPhase {
  starting,
  explaining,
  aiming,
  denied,
  unavailable,
  choosing,
  nothingChosen,
  lifting,
  review,
  failed,
}

@freezed
abstract class SignaturePhotoState with _$SignaturePhotoState {
  const factory({
    required PhotoSource source,
    @Default(PhotoPhase.starting) PhotoPhase phase,
    String? path,
    @Default(defaultLiftStrength) double strength,
    @Default(InkColour.black) InkColour ink,
    InkRegion? crop,
    LiftedSignature? lifted,
    SignFailure? failure,
    @Default(false) bool shotFailed,
    @Default(false) bool busy,
    @Default(false) bool saving,
  }) = _SignaturePhotoState;
}

extension SignaturePhotoChoices on SignaturePhotoState {
  bool get canSave =>
      phase == PhotoPhase.review &&
      lifted != null &&
      failure == null &&
      !busy &&
      !saving;
}
