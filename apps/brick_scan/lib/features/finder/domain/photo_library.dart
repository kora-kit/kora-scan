import 'dart:typed_data';

import 'package:brick_scan/features/finder/domain/found_photo.dart';

abstract interface class PhotoLibrary {
  Future<PhotoAccess> access();

  Future<PhotoAccess> request();

  Future<int> count(DateTime? since);

  Future<List<LibraryPhoto>> page(DateTime? since, int start, int count);

  Future<Uint8List?> reduced(String id);

  Future<String?> original(String id);

  Future<void> changeSelection();

  Future<void> openSettings();
}

abstract interface class FinderIntroStore {
  Future<bool> seen();

  Future<void> markSeen();
}
