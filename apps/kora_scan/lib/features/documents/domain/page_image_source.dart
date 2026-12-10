sealed class PickedImages {
  const new();
}

final class ImagesChosen extends PickedImages {
  const new(this.paths);

  final List<String> paths;
}

final class ImagesNotChosen extends PickedImages {
  const new();
}

abstract interface class PageImageSource {
  Future<PickedImages> pickImages();

  Future<void> discardPicked();
}
