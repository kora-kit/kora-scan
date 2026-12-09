final class ReadablePicture {
  const new(this.path, {this.converted = false});

  final String path;
  final bool converted;
}

abstract interface class PictureConverter {
  Future<ReadablePicture> readable(String path);

  Future<void> release(ReadablePicture picture);
}

final class KeepPictures implements PictureConverter {
  const new();

  @override
  Future<ReadablePicture> readable(String path) async => ReadablePicture(path);

  @override
  Future<void> release(ReadablePicture picture) async {}
}

const _brands = {
  'heic',
  'heix',
  'heim',
  'heis',
  'hevc',
  'hevx',
  'hevm',
  'hevs',
  'heif',
  'mif1',
  'msf1',
};

bool isHeifHeader(List<int> head) {
  if (head.length < 12) return false;
  if (String.fromCharCodes(head.sublist(4, 8)) != 'ftyp') return false;
  return _brands.contains(String.fromCharCodes(head.sublist(8, 12)));
}
