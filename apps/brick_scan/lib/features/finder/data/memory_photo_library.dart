import 'dart:async';
import 'dart:typed_data';

import 'package:brick_scan/features/finder/data/memory_finder_repository.dart';
import 'package:brick_scan/features/finder/domain/found_photo.dart';
import 'package:brick_scan/features/finder/domain/photo_library.dart';

enum MemoryPhotoKind { document, scene, cloudOnly, unreadable }

class MemoryPhoto {
  const new(this.id, this.takenAt, [this.kind = MemoryPhotoKind.document]);

  final String id;
  final DateTime takenAt;
  final MemoryPhotoKind kind;
}

class MemoryPhotoLibrary implements PhotoLibrary {
  new({
    List<MemoryPhoto> photos = const [],
    this.granted = PhotoAccess.full,
    this.current,
    Set<String>? shared,
  }) : photos = [...photos]..sort((a, b) => b.takenAt.compareTo(a.takenAt)),
       shared = shared ?? {};

  final List<MemoryPhoto> photos;
  final Set<String> shared;
  PhotoAccess granted;
  PhotoAccess? current;
  int requests = 0;
  int selectionChanges = 0;
  int settingsOpened = 0;
  final List<String> reads = [];
  String? holdAt;
  Completer<void>? hold;

  List<MemoryPhoto> _visible(DateTime? since) => [
    for (final photo in photos)
      if ((since == null || !photo.takenAt.isBefore(since)) &&
          (current != PhotoAccess.limited || shared.contains(photo.id)))
        photo,
  ];

  @override
  Future<PhotoAccess> access() async => current ?? PhotoAccess.denied;

  @override
  Future<PhotoAccess> request() async {
    requests += 1;
    return current = granted;
  }

  @override
  Future<int> count(DateTime? since) async => _visible(since).length;

  @override
  Future<List<LibraryPhoto>> page(
    DateTime? since,
    int start,
    int count,
  ) async => [
    for (final photo in _visible(since).skip(start).take(count))
      LibraryPhoto(id: photo.id, takenAt: photo.takenAt),
  ];

  @override
  Future<Uint8List?> reduced(String id) async {
    if (id == holdAt) await hold?.future;
    reads.add(id);
    final photo = photos.firstWhere((photo) => photo.id == id);
    return switch (photo.kind) {
      MemoryPhotoKind.cloudOnly => null,
      MemoryPhotoKind.document => Uint8List.fromList([
        MemoryFinderRepository.documentMark,
      ]),
      MemoryPhotoKind.unreadable => Uint8List.fromList([
        MemoryFinderRepository.unreadableMark,
      ]),
      MemoryPhotoKind.scene => Uint8List.fromList([0]),
    };
  }

  @override
  Future<String?> original(String id) async =>
      photos.any((photo) => photo.id == id) ? '$id.jpg' : null;

  @override
  Future<void> changeSelection() async => selectionChanges += 1;

  @override
  Future<void> openSettings() async => settingsOpened += 1;
}

class MemoryFinderIntroStore implements FinderIntroStore {
  new({this.wasSeen = false});

  bool wasSeen;

  @override
  Future<bool> seen() async => wasSeen;

  @override
  Future<void> markSeen() async => wasSeen = true;
}
