import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/look_preview.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/adjust_preview.dart';
import 'package:brick_scan/features/editing/domain/page_edit.dart';
import 'package:brick_scan/features/editing/domain/page_rules.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:brick_scan/features/editing/presentation/look_editor_state.dart';

part 'look_editor_controller.g.dart';

const lookThumbnailSide = 192;
const lookPreviewSide = 1536;

@riverpod
class LookEditorController extends _$LookEditorController {
  final Map<PageLook, LookPreview> _bases = {};
  bool _fetching = false;
  bool _thumbnailsAsked = false;

  @override
  Future<Result<LookEditorState, DocumentFailure>> build(
    String documentId,
    String pageId,
  ) async {
    _bases.clear();
    _fetching = false;
    _thumbnailsAsked = false;
    final repository = ref.read(documentRepositoryProvider);
    final List<ScanPage> pages;
    switch (await repository.getDocument(documentId)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        pages = value.pages;
    }
    final page = pages.where((p) => p.id == pageId).firstOrNull;
    if (page == null) return const Err(DocumentPageNotFound());
    if (scannedOnly(page) != null) return const Err(DocumentPdfPageFixed());
    final adjustment = adjustmentOf(page.brightness, page.contrast);
    final first = await _fetch(page, page.look, adjustment);
    switch (first) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        listenSelf((_, next) {
          if (_thumbnailsAsked || next.value is! Ok) return;
          _thumbnailsAsked = true;
          unawaited(_loadThumbnails());
        });
        return Ok(
          LookEditorState(
            page: page,
            pages: pages,
            look: page.look,
            adjustment: adjustment,
            shown: value,
          ),
        );
    }
  }

  LookEditorState? get _editor => switch (state.value) {
    Ok(:final value) => value,
    _ => null,
  };

  void _edit(LookEditorState Function(LookEditorState state) change) {
    final editor = _editor;
    if (editor != null) state = AsyncData(Ok(change(editor)));
  }

  Future<Result<LookPreview, DocumentFailure>> _fetch(
    ScanPage page,
    PageLook look,
    Adjustment adjustment,
  ) async {
    final live = page.card == null;
    final kept = live ? _bases[look] : null;
    if (kept != null) return Ok(kept);
    final result = await ref
        .read(documentRepositoryProvider)
        .previewLook(
          page.id,
          look: look,
          maxSide: lookPreviewSide,
          adjustment: live ? null : adjustment,
        );
    if (result case Ok(:final value) when live) _bases[look] = value;
    return result;
  }

  Future<void> _loadThumbnails() async {
    final repository = ref.read(documentRepositoryProvider);
    for (final look in PageLook.values) {
      if (!ref.mounted || _editor == null) return;
      final result = await repository.previewLook(
        pageId,
        look: look,
        maxSide: lookThumbnailSide,
        adjustment: unchangedAdjustment,
      );
      if (!ref.mounted) return;
      _edit(
        (s) => switch (result) {
          Ok(:final value) => s.copyWith(
            thumbnails: {...s.thumbnails, look: value.image},
          ),
          Err() => s.copyWith(missing: {...s.missing, look}),
        },
      );
    }
  }

  Future<void> _show() async {
    if (_fetching) return;
    _fetching = true;
    try {
      while (ref.mounted) {
        final editor = _editor;
        if (editor == null || !editor.rendering) return;
        final look = editor.look;
        final adjustment = editor.adjustment;
        final result = await _fetch(editor.page, look, adjustment);
        if (!ref.mounted) return;
        switch (result) {
          case Ok(:final value):
            _edit((s) => s.copyWith(shown: value));
          case Err(:final failure):
            final current = _editor;
            if (current?.look == look && current?.adjustment == adjustment) {
              _edit((s) => s.copyWith(failure: failure));
              return;
            }
        }
      }
    } finally {
      _fetching = false;
    }
  }

  Future<void> choose(PageLook look) {
    _edit((s) => s.copyWith(look: look, failure: null));
    return _show();
  }

  void adjust(Adjustment adjustment) {
    _edit((s) => s.copyWith(adjustment: adjustment, failure: null));
    unawaited(_show());
  }

  void setBrightness(int brightness) {
    final editor = _editor;
    if (editor == null) return;
    adjust(adjustmentOf(brightness, editor.adjustment.contrast));
  }

  void setContrast(int contrast) {
    final editor = _editor;
    if (editor == null) return;
    adjust(adjustmentOf(editor.adjustment.brightness, contrast));
  }

  void useForEveryPage({required bool on}) =>
      _edit((s) => s.copyWith(everyPage: on));

  Future<DocumentFailure?> confirm() async {
    final editor = _editor;
    if (editor == null || !editor.changed) return null;
    final targets = editor.everyPage ? editor.scanned : [editor.page];
    final looks = [
      for (final target in targets)
        if (target.look != editor.look) target,
    ];
    final adjusts = targets.any(
      (target) =>
          adjustmentOf(target.brightness, target.contrast) != editor.adjustment,
    );
    final failure = await ref
        .read(editHistoryProvider(documentId).notifier)
        .applyEach(
          [
            if (looks.isNotEmpty)
              LookEdit(
                before: {for (final target in looks) target.id: target.look},
                after: {for (final target in looks) target.id: editor.look},
              ),
            if (adjusts)
              AdjustEdit(
                before: {
                  for (final target in targets)
                    target.id: adjustmentOf(target.brightness, target.contrast),
                },
                after: {
                  for (final target in targets) target.id: editor.adjustment,
                },
                documentId: editor.everyPage ? documentId : null,
              ),
          ],
          onProgress: (_) {},
          cancelled: () => false,
        );
    if (failure != null && ref.mounted) {
      _edit((s) => s.copyWith(failure: failure));
    }
    return failure;
  }
}
