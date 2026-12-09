enum CaptureMode { oneDocument, documentPerCapture }

abstract interface class CaptureModeStore {
  Future<CaptureMode> read();

  Future<void> write(CaptureMode mode);
}
