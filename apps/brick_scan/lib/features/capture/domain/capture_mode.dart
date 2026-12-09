enum CaptureMode { oneDocument, documentPerCapture, idCard }

abstract interface class CaptureModeStore {
  Future<CaptureMode> read();

  Future<void> write(CaptureMode mode);
}
