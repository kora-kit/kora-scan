sealed class CaptureFailure {
  const new();
}

final class CaptureUnreadable extends CaptureFailure {
  const new();
}

final class CaptureTooLarge extends CaptureFailure {
  const new();
}

final class CaptureCameraStopped extends CaptureFailure {
  const new();
}

final class CaptureNotFound extends CaptureFailure {
  const new();
}

final class CaptureUnexpected extends CaptureFailure {
  const new(this.code);

  final String code;
}
