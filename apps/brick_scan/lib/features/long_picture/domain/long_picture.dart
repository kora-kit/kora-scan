enum LongPictureWidth {
  standard(1080),
  narrow(720);

  new(this.pixels);

  final int pixels;
}

typedef LongPicture = ({String path, int width, int height, int pageCount});

sealed class LongPictureFailure {
  const new();
}

final class LongPictureCancelled extends LongPictureFailure {
  const new();
}

final class LongPictureTooTall extends LongPictureFailure {
  const new();
}

final class LongPictureBusy extends LongPictureFailure {
  const new();
}

final class LongPictureDocumentMissing extends LongPictureFailure {
  const new();
}

final class LongPicturePageUnreadable extends LongPictureFailure {
  const new();
}

final class LongPictureNotWritten extends LongPictureFailure {
  const new();
}

final class LongPicturePhotosDenied extends LongPictureFailure {
  const new();
}

final class LongPictureNotSaved extends LongPictureFailure {
  const new();
}

final class LongPictureUnexpected extends LongPictureFailure {
  const new(this.code);

  final String code;
}
