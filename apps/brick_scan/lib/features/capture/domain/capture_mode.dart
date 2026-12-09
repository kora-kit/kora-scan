enum CaptureMode { oneDocument, documentPerCapture, idCard }

abstract interface class CaptureModeStore {
  Future<CaptureMode> read();

  Future<void> write(CaptureMode mode);
}

abstract interface class AutoCaptureStore {
  Future<bool> read();

  Future<void> write({required bool on});
}
