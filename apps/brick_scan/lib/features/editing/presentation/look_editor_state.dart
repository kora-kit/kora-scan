import 'dart:typed_data';

import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/look_preview.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/adjust_preview.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/domain/page_rules.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'look_editor_state.freezed.dart';

@freezed
abstract class LookEditorState with _$LookEditorState {
  const factory({
    required ScanPage page,
    required List<ScanPage> pages,
    required PageLook look,
    required Adjustment adjustment,
    required LookPreview shown,
    @Default(<PageLook, Uint8List>{}) Map<PageLook, Uint8List> thumbnails,
    @Default(<PageLook>{}) Set<PageLook> missing,
    @Default(false) bool everyPage,
    DocumentFailure? failure,
  }) = _LookEditorState;

  const new _();

  Adjustment get stored => adjustmentOf(page.brightness, page.contrast);

  List<ScanPage> get scanned => [
    for (final other in pages)
      if (scannedOnly(other) == null) other,
  ];

  bool get offersEveryPage => scanned.length > 1;

  bool get changed =>
      look != page.look || adjustment != stored || (everyPage && spreads);

  bool get spreads => scanned.any(
    (other) =>
        other.id != page.id &&
        (other.look != look ||
            adjustmentOf(other.brightness, other.contrast) != adjustment),
  );

  bool get rendering =>
      shown.look != look ||
      (shown.adjustment != null && shown.adjustment != adjustment);

  List<double>? get matrix => shown.adjustment != null
      ? null
      : lookMatrix(adjustment, inkThreshold: shown.inkThreshold);
}
