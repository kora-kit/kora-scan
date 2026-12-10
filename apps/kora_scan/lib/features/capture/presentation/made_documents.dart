part of 'capture_controller.dart';

mixin _MadeDocuments on _Store {
  PageLook get _look =>
      ref.read(captureSettingsControllerProvider.notifier).lookForNewPages;

  Future<String?> _makeDocument(
    CapturedPage page,
    TitleFor titleFor, {
    bool facing = false,
    bool rightFirst = false,
    PageSize? size,
  }) async {
    final captures = ref.read(captureRepositoryProvider);
    final made = await captures.finish(
      folderId: state.folderId,
      title: titleFor(page.capturedAt, facing ? 2 : 1),
      pages: [page],
      look: _look,
      facing: facing ? const {0} : const {},
      rightFirst: rightFirst,
      size: size,
    );
    switch (made) {
      case Err(:final failure):
        await captures.discard([page.fileId]);
        state = state.copyWith(storing: false, failure: failure);
        return null;
      case Ok(value: final documentId):
        _refreshLibrary();
        return documentId;
    }
  }

  Future<void> _storeAsDocument(
    String path,
    TitleFor titleFor, {
    required bool facing,
  }) async {
    final stored = await _keep(path);
    if (stored case Ok(value: final page)) {
      final rightFirst =
          ref
              .read(captureSettingsControllerProvider.notifier)
              .current
              .rightPageFirst ??
          false;
      final documentId = await _makeDocument(
        page,
        titleFor,
        facing: facing,
        rightFirst: rightFirst,
      );
      if (documentId != null) await _placeMade(page, documentId);
    }
  }

  Future<void> _placeMade(CapturedPage page, String documentId) async {
    final retaking = state.retaking;
    final items = [...state.items];
    final replaced = retaking == null ? null : items.elementAtOrNull(retaking);
    final item = TrayItem.made(page, documentId);
    if (retaking != null && replaced is MadeItem) {
      items[retaking] = item;
      await ref
          .read(captureRepositoryProvider)
          .moveToRecentlyDeleted(replaced.documentId);
    } else {
      items.add(item);
    }
    state = state.copyWith(
      items: items,
      storing: false,
      retaking: null,
      shot: _shot(page, documentId: documentId),
    );
  }

  Future<void> _storeBusinessCard(
    String path,
    TitleFor titleFor, {
    required bool perCapture,
  }) async {
    final stored = await _keep(path);
    if (stored case Ok(value: final page)) {
      final documentId = await _makeDocument(
        page,
        titleFor,
        size: PageSize.idCard,
      );
      if (documentId == null) return;
      if (perCapture) {
        await _placeMade(page, documentId);
      } else {
        state = state.copyWith(storing: false, opened: documentId);
      }
    }
  }

  Future<void> _storeCardSide(
    String path,
    TitleFor titleFor,
    PageSize paper, {
    required bool perCapture,
  }) async {
    final front = state.cardFront;
    final stored = await _keep(path);
    if (stored case Ok(value: final side)) {
      if (front == null) {
        state = state.copyWith(
          cardFront: side,
          storing: false,
          shot: _shot(side),
        );
        return;
      }
      await _makeCard(front, side, titleFor, paper, perCapture: perCapture);
    }
  }

  Future<void> finishCard(
    TitleFor titleFor, {
    PageSize paper = PageSize.a4,
  }) async {
    final front = state.cardFront;
    if (front == null || state.storing) return;
    final perCapture =
        ref.read(captureSettingsControllerProvider.notifier).current.session ==
            SessionMode.perCapture &&
        !state.addingToDocument;
    await _makeCard(front, null, titleFor, paper, perCapture: perCapture);
  }

  Future<void> _makeCard(
    CapturedPage front,
    CapturedPage? back,
    TitleFor titleFor,
    PageSize paper, {
    required bool perCapture,
  }) async {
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
        state = state.copyWith(storing: false, failure: failure);
      case Ok(value: final documentId):
        await _applyCardLayout(documentId, paper, twoSided: back != null);
        state = state.copyWith(storing: false, cardFront: null);
        _refreshLibrary();
        if (perCapture) {
          await _placeMade(front, documentId);
        } else {
          state = state.copyWith(opened: documentId);
        }
    }
  }

  Future<void> _applyCardLayout(
    String documentId,
    PageSize paper, {
    required bool twoSided,
  }) async {
    final layout = ref
        .read(captureSettingsControllerProvider.notifier)
        .current
        .cardLayout;
    if (!twoSided || layout == CardLayout.oneSheet) return;
    await ref
        .read(documentRepositoryProvider)
        .setCardLayout(documentId, layout, paper: paper);
  }

  Future<void> retakeFront() async {
    final front = state.cardFront;
    if (front == null || state.storing) return;
    state = state.copyWith(cardFront: null);
    await ref.read(captureRepositoryProvider).discard([front.fileId]);
  }

  Future<void> keepFrontAsPage() async {
    final front = state.cardFront;
    if (front == null) return;
    state = state.copyWith(
      cardFront: null,
      items: [...state.items, TrayItem.pending(front)],
    );
  }

  Future<void> saveSessionPages(TitleFor titleFor) async {
    final pending = state.pending;
    if (pending.isEmpty) return;
    final pages = [for (final item in pending) item.page];
    final made = await ref
        .read(captureRepositoryProvider)
        .finish(
          folderId: state.folderId,
          title: titleFor(pages.first.capturedAt, state.pendingPageCount),
          pages: pages,
          look: _look,
          facing: {
            for (final (index, item) in pending.indexed)
              if (item.facing) index,
          },
        );
    switch (made) {
      case Err(:final failure):
        state = state.copyWith(failure: failure);
      case Ok(value: final documentId):
        state = state.copyWith(
          items: [
            ...state.items.whereType<MadeItem>(),
            TrayItem.made(pages.first, documentId),
          ],
        );
        _refreshLibrary();
    }
  }

  Future<void> chooseGuide(CaptureGuide guide) async {
    final settings = ref.read(captureSettingsControllerProvider.notifier);
    if (guide == settings.current.guide) return;
    await settings.setGuide(guide);
  }

  Future<void> chooseSession(SessionMode session) async {
    final settings = ref.read(captureSettingsControllerProvider.notifier);
    if (session == settings.current.session) return;
    await settings.setSession(session);
    if (state.items.isNotEmpty) {
      state = state.copyWith(note: CaptureNote.sessionLater);
    }
  }
}
