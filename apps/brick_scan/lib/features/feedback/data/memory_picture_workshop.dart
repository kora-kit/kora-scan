import 'dart:convert';
import 'dart:typed_data';

import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';

final Uint8List onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

class MemoryPictureWorkshop implements PictureWorkshop {
  new({this.unreadable = const {}, this.burnFails = false});

  Set<String> unreadable;
  bool burnFails;
  final opened = <String>[];
  final burned = <FeedbackPicture>[];

  @override
  Future<OpenedPicture?> open(String path) async {
    opened.add(path);
    if (unreadable.contains(path)) return null;
    return (bytes: onePixelPng, width: 4, height: 3);
  }

  @override
  Future<Uint8List?> burn(FeedbackPicture picture) async {
    if (burnFails) return null;
    burned.add(picture);
    return Uint8List.fromList([...picture.bytes, picture.marks.length]);
  }
}
