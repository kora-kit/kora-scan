import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'capture_state.freezed.dart';

const maxCapturedPages = 200;

enum CapturePhase { starting, explaining, live, paused, denied, unavailable }

enum TorchStatus { unknown, ready, missing, refused }

enum CaptureNote { intro, guideOn, sessionLater, autoLight }

@freezed
sealed class TrayItem with _$TrayItem {
  const factory pending(CapturedPage page, {@Default(false) bool facing}) =
      PendingItem;

  const factory made(CapturedPage page, String documentId) = MadeItem;

  const new _();

  int get pageCount => switch (this) {
    PendingItem(facing: true) => 2,
    _ => 1,
  };
}

@freezed
abstract class CaptureState with _$CaptureState {
  const factory({
    @Default(CapturePhase.starting) CapturePhase phase,
    @Default([]) List<TrayItem> items,
    CapturedPage? cardFront,
    int? retaking,
    @Default(false) bool storing,
    CaptureFailure? failure,
    String? folderId,
    String? documentId,
    String? opened,
    List<String>? openedAll,
    int? leftWithDocuments,
    @Default(TorchStatus.unknown) TorchStatus torch,
    @Default(false) bool lit,
    @Default(ZoomRange.fixed) ZoomRange zoomRange,
    @Default(1) double zoom,
    Offset? focus,
    @Default(false) bool focusHeld,
    CaptureNote? note,
    ({int index, TrayItem item})? removed,
    @Default(0) int covered,
    @Default([]) List<PageCode> codes,
    @Default(false) bool autoPaused,
    @Default(0) int shutters,
    ({int serial, CapturedPage page, String? documentId})? shot,
  }) = _CaptureState;

  const new _();

  List<PendingItem> get pending => [
    for (final item in items)
      if (item case final PendingItem pending) pending,
  ];

  int get pendingPageCount =>
      pending.fold(0, (sum, item) => sum + item.pageCount);

  int get pageCount =>
      items.fold(0, (sum, item) => sum + item.pageCount) +
      (cardFront == null ? 0 : 1);

  int get documentCount => items.whereType<MadeItem>().length;

  bool get full => retaking == null && pendingPageCount >= maxCapturedPages;

  bool get busy => storing || covered > 0 || phase != CapturePhase.live;

  bool get addingToDocument => documentId != null;

  double get _zoomStep => (zoomRange.max - zoomRange.min) / 10;

  double get zoomCloser => zoomRange.clamp(zoom + _zoomStep);

  double get zoomFarther => zoomRange.clamp(zoom - _zoomStep);

  DateTime? get startedAt =>
      items.firstOrNull?.page.capturedAt ?? cardFront?.capturedAt;
}
