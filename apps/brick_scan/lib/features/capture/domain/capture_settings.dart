import 'package:brick_scan/features/documents/domain/card_layout.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'capture_settings.freezed.dart';

enum CaptureGuide { document, idCard, book, businessCard }

enum SessionMode { oneDocument, perCapture }

enum LightMode {
  auto,
  on,
  off;

  LightMode get next => switch (this) {
    LightMode.auto => LightMode.on,
    LightMode.on => LightMode.off,
    LightMode.off => LightMode.auto,
  };
}

@freezed
abstract class CaptureSettings with _$CaptureSettings {
  const factory({
    @Default(false) bool autoCapture,
    @Default(SessionMode.oneDocument) SessionMode session,
    @Default(CaptureGuide.document) CaptureGuide guide,
    @Default(LightMode.auto) LightMode light,
    @Default(false) bool grid,
    @Default(PageLook.cleanColour) PageLook look,
    @Default(true) bool findImportEdges,
    bool? rightPageFirst,
    @Default(false) bool introduced,
    @Default(CardLayout.oneSheet) CardLayout cardLayout,
  }) = _CaptureSettings;
}

abstract interface class CaptureSettingsStore {
  Future<CaptureSettings> read();

  Future<void> write(CaptureSettings settings);
}
