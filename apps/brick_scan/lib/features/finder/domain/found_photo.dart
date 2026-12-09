import 'package:flutter/foundation.dart';

enum PhotoAccess { full, limited, denied }

enum FinderWindow {
  threeMonths(92),
  year(366),
  everything(null);

  new(this.days);

  final int? days;
}

typedef OutlinePoint = ({double x, double y});

@immutable
class LibraryPhoto {
  const new({required this.id, required this.takenAt});

  final String id;
  final DateTime takenAt;
}

@immutable
class PhotoOutline {
  const new({required this.corners, required this.aspect});

  final List<OutlinePoint> corners;
  final double aspect;
}

@immutable
class FoundPhoto {
  const new({
    required this.id,
    required this.takenAt,
    required this.thumbnail,
    required this.outline,
  });

  final String id;
  final DateTime takenAt;
  final Uint8List thumbnail;
  final PhotoOutline outline;
}
