import 'dart:ui';

import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_drag.freezed.dart';
part 'library_drag.g.dart';

@freezed
sealed class DropTarget with _$DropTarget {
  const factory folder(String? id, String name) = DropInFolder;

  const factory newFolder() = DropInNewFolder;

  const factory bin() = DropInBin;
}

@freezed
abstract class LibraryDragState with _$LibraryDragState {
  const factory({
    required List<ScanDocument> documents,
    required ScanDocument lead,
    required Offset position,
    DropTarget? over,
  }) = _LibraryDragState;

  const new _();

  bool accepts(DropTarget target) => switch (target) {
    DropInFolder(:final id) => documents.any(
      (document) => document.folderId != id,
    ),
    DropInNewFolder() || DropInBin() => true,
  };
}

@riverpod
class LibraryDrag extends _$LibraryDrag {
  @override
  LibraryDragState? build() => null;

  void begin(List<ScanDocument> documents, String leadId, Offset position) {
    if (documents.isEmpty) return;
    state = LibraryDragState(
      documents: documents,
      lead: documents.firstWhere(
        (document) => document.id == leadId,
        orElse: () => documents.first,
      ),
      position: position,
    );
  }

  void move(Offset position, DropTarget? over) {
    final current = state;
    if (current == null) return;
    state = current.copyWith(
      position: position,
      over: over != null && current.accepts(over) ? over : null,
    );
  }

  LibraryDragState? end() {
    final ended = state;
    state = null;
    return ended;
  }
}
