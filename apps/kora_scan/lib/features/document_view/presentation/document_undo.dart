import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_undo.g.dart';

typedef UndoOffer = ({String message, Future<void> Function() undo});

@riverpod
class DocumentUndo extends _$DocumentUndo {
  @override
  UndoOffer? build(String documentId) => null;

  void offer(String message, Future<void> Function() undo) =>
      state = (message: message, undo: undo);

  void clear() => state = null;

  Future<void> undo() async {
    final offer = state;
    state = null;
    await offer?.undo();
  }
}
