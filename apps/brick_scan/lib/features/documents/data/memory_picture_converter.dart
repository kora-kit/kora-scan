import 'package:brick_scan/features/documents/domain/picture_converter.dart';

class MemoryPictureConverter implements PictureConverter {
  new({Map<String, String>? converts}) : converts = converts ?? {};

  final Map<String, String> converts;
  final asked = <String>[];
  final released = <String>[];

  @override
  Future<ReadablePicture> readable(String path) async {
    asked.add(path);
    return switch (converts[path]) {
      final made? => ReadablePicture(made, converted: true),
      null => ReadablePicture(path),
    };
  }

  @override
  Future<void> release(ReadablePicture picture) async {
    if (picture.converted) released.add(picture.path);
  }
}
