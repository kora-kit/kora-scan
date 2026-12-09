part of 'capture_controller.dart';

mixin _MadeDocuments on _$CaptureController {
  Future<void> _storeAsDocument(String path, TitleFor titleFor) async {
    final captures = ref.read(captureRepositoryProvider);
    final stored = await captures.store(path, folderId: state.folderId);
    if (stored case Err(:final failure)) {
      state = state.copyWith(storing: false, failure: failure);
      return;
    }
    final page = (stored as Ok<CapturedPage, CaptureFailure>).value;
    final made = await captures.finish(
      folderId: state.folderId,
      title: titleFor(page.capturedAt, 1),
      pages: [page],
    );
    switch (made) {
      case Err(:final failure):
        await captures.discard([page.fileId]);
        state = state.copyWith(storing: false, failure: failure);
      case Ok(value: final documentId):
        await _placeDocument(page, documentId);
    }
  }

  Future<void> _placeDocument(CapturedPage page, String documentId) async {
    final retaking = state.retaking;
    final pages = [...state.pages];
    final ids = [...state.documentIds];
    if (retaking != null && retaking < ids.length) {
      final replaced = ids[retaking];
      pages[retaking] = page;
      ids[retaking] = documentId;
      await ref.read(captureRepositoryProvider).moveToRecentlyDeleted(replaced);
    } else {
      pages.add(page);
      ids.add(documentId);
    }
    state = state.copyWith(
      pages: pages,
      documentIds: ids,
      storing: false,
      retaking: null,
    );
    ref.invalidate(folderDocumentsControllerProvider);
  }

  Future<void> _makeCard(
    CapturedPage front,
    CapturedPage? back,
    TitleFor titleFor,
    PageSize paper,
  ) async {
    final made = await ref
        .read(captureRepositoryProvider)
        .finishCard(
          folderId: state.folderId,
          title: titleFor(front.capturedAt, 1),
          paper: paper,
          front: front,
          back: back,
        );
    switch (made) {
      case Err(:final failure):
        state = state.copyWith(failure: failure);
      case Ok(value: final documentId):
        state = state.copyWith(pages: const [], madeCard: documentId);
        ref
          ..invalidate(folderDocumentsControllerProvider)
          ..invalidate(pendingCaptureCountProvider);
    }
  }
}
