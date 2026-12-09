import 'package:brick_scan/features/document_view/domain/document_tool.dart';

const maxIncomingPictureBytes = 50000000;
const int maxIncomingPdfBytes = 200 * 1024 * 1024;
const int maxIncomingPictures = maxDocumentPages;
const incomingHeadLength = 1024;

enum IncomingKind { picture, pdf }

enum IncomingRefusal { unsupported, tooLarge, tooMany, unreadable }

sealed class IncomingItem {
  const new();
}

final class IncomingFile extends IncomingItem {
  const new({required this.path, required this.name, required this.kind});

  final String path;
  final String name;
  final IncomingKind kind;
}

final class IncomingRefused extends IncomingItem {
  const new(this.refusal);

  final IncomingRefusal refusal;
}

class IncomingBatch {
  const new({required this.id, required this.items});

  final String id;
  final List<IncomingItem> items;
}

abstract interface class IncomingFiles {
  Future<IncomingBatch?> initial();

  Stream<IncomingBatch> get batches;

  Future<void> discard(IncomingBatch batch);
}

const _jpeg = [0xFF, 0xD8, 0xFF];
const _png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
const _pdf = [0x25, 0x50, 0x44, 0x46, 0x2D];

bool _matchesAt(List<int> head, List<int> mark, int at) {
  if (head.length < at + mark.length) return false;
  for (var i = 0; i < mark.length; i++) {
    if (head[at + i] != mark[i]) return false;
  }
  return true;
}

IncomingKind? incomingKindOf(List<int> head) {
  if (_matchesAt(head, _jpeg, 0) || _matchesAt(head, _png, 0)) {
    return IncomingKind.picture;
  }
  final last = head.length < incomingHeadLength
      ? head.length
      : incomingHeadLength;
  for (var at = 0; at + _pdf.length <= last; at++) {
    if (_matchesAt(head, _pdf, at)) return IncomingKind.pdf;
  }
  return null;
}

IncomingItem inspectIncoming({
  required String path,
  required String name,
  required int length,
  required List<int> head,
}) {
  final kind = incomingKindOf(head);
  if (kind == null) return const IncomingRefused(IncomingRefusal.unsupported);
  final limit = switch (kind) {
    IncomingKind.picture => maxIncomingPictureBytes,
    IncomingKind.pdf => maxIncomingPdfBytes,
  };
  if (length > limit) return const IncomingRefused(IncomingRefusal.tooLarge);
  return IncomingFile(path: path, name: name, kind: kind);
}
