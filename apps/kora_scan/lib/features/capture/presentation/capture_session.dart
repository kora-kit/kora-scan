part of 'capture_controller.dart';

mixin _Store on _$CaptureController {
  Future<Result<CapturedPage, CaptureFailure>> _keep(
    String path, {
    String? replacing,
  }) async {
    final stored = await ref
        .read(captureRepositoryProvider)
        .store(path, folderId: state.folderId, replacing: replacing);
    if (stored case Err(:final failure)) {
      state = state.copyWith(storing: false, failure: failure);
    }
    return stored;
  }

  ({int serial, CapturedPage page, String? documentId}) _shot(
    CapturedPage page, {
    String? documentId,
  }) => (serial: state.shutters, page: page, documentId: documentId);

  void _refreshLibrary() {
    ref
      ..invalidate(folderDocumentsControllerProvider)
      ..invalidate(pendingCaptureCountProvider);
  }
}

mixin _Session on _Store {
  List<String> get _madeDocuments => [
    for (final item in state.items)
      if (item case MadeItem(:final documentId)) documentId,
  ];

  void _leaveWith(List<String> documents) {
    state = switch (documents) {
      [] => state.copyWith(leftWithDocuments: 0),
      [final only] => state.copyWith(opened: only),
      _ => state.copyWith(openedAll: documents),
    };
  }

  Future<void> done(TitleFor titleFor, {required bool rightFirst}) async {
    await commitRemoval();
    final pending = state.pending;
    if (pending.isEmpty) {
      _leaveWith(_madeDocuments);
      return;
    }
    final settings = ref.read(captureSettingsControllerProvider.notifier);
    final captures = ref.read(captureRepositoryProvider);
    final pages = [for (final item in pending) item.page];
    final documentId = state.documentId;
    final result = documentId != null
        ? await captures.addToDocument(
            documentId: documentId,
            pages: pages,
            look: settings.lookForNewPages,
          )
        : await captures.finish(
            folderId: state.folderId,
            title: titleFor(
              state.startedAt ?? pages.first.capturedAt,
              state.pendingPageCount,
            ),
            pages: pages,
            look: settings.lookForNewPages,
            facing: {
              for (final (index, item) in pending.indexed)
                if (item.facing) index,
            },
            rightFirst: rightFirst,
          );
    switch (result) {
      case Err(:final failure):
        state = state.copyWith(failure: failure);
      case Ok(value: final id):
        final made = _madeDocuments;
        state = state.copyWith(
          items: state.items.whereType<MadeItem>().toList(),
          retaking: null,
        );
        _refreshLibrary();
        unawaited(ref.read(textQueueProvider.notifier).resumePending());
        _leaveWith(documentId == null ? [...made, id] : const []);
    }
  }

  Future<void> importPictures() async {
    await commitRemoval();
    final source = ref.read(pageImageSourceProvider);
    final picked = await source.pickImages();
    if (picked is! ImagesChosen) return;
    state = state.copyWith(storing: true, failure: null, note: null);
    try {
      for (final path in picked.paths) {
        if (state.full) break;
        final stored = await _keep(path);
        if (stored case Ok(value: final page)) {
          state = state.copyWith(
            items: [...state.items, TrayItem.pending(page)],
          );
        }
      }
    } finally {
      await source.discardPicked();
      state = state.copyWith(storing: false);
      ref.invalidate(pendingCaptureCountProvider);
    }
  }

  Future<void> discardAll() async {
    await commitRemoval();
    final ids = [
      for (final item in state.pending) item.page.fileId,
      ?state.cardFront?.fileId,
    ];
    if (ids.isNotEmpty) {
      await ref.read(captureRepositoryProvider).discard(ids);
    }
    state = state.copyWith(
      items: state.items.whereType<MadeItem>().toList(),
      cardFront: null,
      retaking: null,
    );
    ref.invalidate(pendingCaptureCountProvider);
  }

  Future<CaptureFailure?> setCorners(String fileId, PageCorners corners) async {
    final saved = await ref
        .read(captureRepositoryProvider)
        .setCorners(fileId, corners);
    switch (saved) {
      case Err(:final failure):
        return failure;
      case Ok(value: final page):
        state = state.copyWith(
          items: [
            for (final item in state.items)
              if (item case PendingItem(page: CapturedPage(fileId: final id))
                  when id == fileId)
                item.copyWith(page: page)
              else
                item,
          ],
        );
        return null;
    }
  }

  Future<void> retake(int index) async {
    await commitRemoval();
    state = state.copyWith(retaking: index);
  }

  void cancelRetake() => state = state.copyWith(retaking: null);

  Future<bool> remove(int index) async {
    await commitRemoval();
    final item = state.items.elementAtOrNull(index);
    if (item == null) return state.items.isEmpty;
    if (item case PendingItem(:final page)) {
      final marked = await ref
          .read(captureRepositoryProvider)
          .remove(page.fileId);
      if (marked case Err(:final failure)) {
        state = state.copyWith(failure: failure);
        return false;
      }
      ref.invalidate(pendingCaptureCountProvider);
    }
    state = state.copyWith(
      items: [...state.items]..removeAt(index),
      removed: (index: index, item: item),
      retaking: null,
    );
    return state.items.isEmpty;
  }

  Future<void> undoRemove() async {
    final removed = state.removed;
    if (removed == null) return;
    state = state.copyWith(removed: null);
    if (removed.item case PendingItem(:final page)) {
      final restored = await ref
          .read(captureRepositoryProvider)
          .restore(page.fileId);
      if (restored case Err(:final failure)) {
        state = state.copyWith(failure: failure);
        return;
      }
      ref.invalidate(pendingCaptureCountProvider);
    }
    final items = [...state.items]
      ..insert(removed.index.clamp(0, state.items.length), removed.item);
    state = state.copyWith(items: items);
  }

  Future<void> commitRemoval() async {
    final removed = state.removed;
    if (removed == null) return;
    state = state.copyWith(removed: null);
    final captures = ref.read(captureRepositoryProvider);
    final result = switch (removed.item) {
      PendingItem() => await captures.finaliseRemoved(),
      MadeItem(:final documentId) => await captures.moveToRecentlyDeleted(
        documentId,
      ),
    };
    if (result case Err(:final failure)) {
      state = state.copyWith(failure: failure);
    }
    _refreshLibrary();
  }

  Future<void> move(int from, int to) async {
    await commitRemoval();
    final items = [...state.items];
    if (from < 0 || from >= items.length || to < 0 || to >= items.length) {
      return;
    }
    items.insert(to, items.removeAt(from));
    final previous = state.items;
    state = state.copyWith(items: items);
    final order = [
      for (final item in items)
        if (item case PendingItem(:final page)) page.fileId,
    ];
    final reordered = await ref.read(captureRepositoryProvider).reorder(order);
    if (reordered case Err(:final failure)) {
      state = state.copyWith(items: previous, failure: failure);
    }
  }
}
