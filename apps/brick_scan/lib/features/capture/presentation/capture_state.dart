import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/capture_mode.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'capture_state.freezed.dart';

const maxCapturedPages = 200;

enum CapturePhase { starting, explaining, live, paused, denied, unavailable }

@freezed
abstract class CaptureState with _$CaptureState {
  const factory({
    @Default(CapturePhase.starting) CapturePhase phase,
    @Default([]) List<CapturedPage> pages,
    @Default(CaptureMode.oneDocument) CaptureMode mode,
    @Default([]) List<String> documentIds,
    int? retaking,
    @Default(false) bool storing,
    CaptureFailure? failure,
    String? folderId,
    String? madeCard,
    @Default(false) bool autoCapture,
  }) = _CaptureState;

  const new _();

  bool get full => retaking == null && pages.length >= maxCapturedPages;

  DateTime? get startedAt => pages.firstOrNull?.capturedAt;

  bool get perCapture => mode == CaptureMode.documentPerCapture;

  bool get modeLocked => pages.isNotEmpty || storing;

  bool get idCard => mode == CaptureMode.idCard;
}
