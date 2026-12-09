import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/page_trim.dart';

enum PageEditKind { look, size, rotate, corners, order, flatten, adjust, trim }

typedef Adjustment = ({int brightness, int contrast});

sealed class PageEdit {
  const new();

  PageEditKind get kind;

  List<String> get pageIds;

  PageEdit get inverse;
}

final class LookEdit extends PageEdit {
  const new({required this.before, required this.after});

  final Map<String, PageLook> before;
  final Map<String, PageLook> after;

  @override
  PageEditKind get kind => PageEditKind.look;

  @override
  List<String> get pageIds => [...after.keys];

  @override
  PageEdit get inverse => LookEdit(before: after, after: before);
}

final class SizeEdit extends PageEdit {
  const new({required this.before, required this.after});

  final Map<String, PageSize?> before;
  final Map<String, PageSize?> after;

  @override
  PageEditKind get kind => PageEditKind.size;

  @override
  List<String> get pageIds => [...after.keys];

  @override
  PageEdit get inverse => SizeEdit(before: after, after: before);
}

final class RotateEdit extends PageEdit {
  const new({required this.pageIds, required this.quarterTurns});

  @override
  final List<String> pageIds;
  final int quarterTurns;

  @override
  PageEditKind get kind => PageEditKind.rotate;

  @override
  PageEdit get inverse =>
      RotateEdit(pageIds: pageIds, quarterTurns: (4 - quarterTurns % 4) % 4);
}

final class CornersEdit extends PageEdit {
  const new({
    required this.pageId,
    required this.before,
    required this.after,
    this.back = false,
  });

  final String pageId;
  final PageCorners? before;
  final PageCorners? after;
  final bool back;

  @override
  PageEditKind get kind => PageEditKind.corners;

  @override
  List<String> get pageIds => [pageId];

  @override
  PageEdit get inverse =>
      CornersEdit(pageId: pageId, before: after, after: before, back: back);
}

final class OrderEdit extends PageEdit {
  const new({required this.before, required this.after, required this.moved});

  final List<String> before;
  final List<String> after;
  final List<String> moved;

  @override
  PageEditKind get kind => PageEditKind.order;

  @override
  List<String> get pageIds => moved;

  @override
  PageEdit get inverse => OrderEdit(before: after, after: before, moved: moved);
}

final class FlattenEdit extends PageEdit {
  const new({required this.pageId, required this.on});

  final String pageId;
  final bool on;

  @override
  PageEditKind get kind => PageEditKind.flatten;

  @override
  List<String> get pageIds => [pageId];

  @override
  PageEdit get inverse => FlattenEdit(pageId: pageId, on: !on);
}

final class AdjustEdit extends PageEdit {
  const new({required this.before, required this.after, this.documentId});

  final Map<String, Adjustment> before;
  final Map<String, Adjustment> after;
  final String? documentId;

  @override
  PageEditKind get kind => PageEditKind.adjust;

  @override
  List<String> get pageIds => [...after.keys];

  @override
  PageEdit get inverse => AdjustEdit(before: after, after: before);
}

final class TrimEdit extends PageEdit {
  const new({required this.pageId, required this.before, required this.after});

  final String pageId;
  final PageTrim? before;
  final PageTrim? after;

  @override
  PageEditKind get kind => PageEditKind.trim;

  @override
  List<String> get pageIds => [pageId];

  @override
  PageEdit get inverse =>
      TrimEdit(pageId: pageId, before: after, after: before);
}

final class CombinedEdit extends PageEdit {
  const new(this.edits);

  final List<PageEdit> edits;

  @override
  PageEditKind get kind => edits.first.kind;

  @override
  List<String> get pageIds => [for (final edit in edits) ...edit.pageIds];

  @override
  PageEdit get inverse =>
      CombinedEdit([for (final edit in edits.reversed) edit.inverse]);
}
