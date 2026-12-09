import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/domain/hint_tracker.dart';
import 'package:brick_scan/features/capture/domain/outline_tracker.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/capture/presentation/capture_preview.dart';
import 'package:brick_scan/features/capture/presentation/capture_settings_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_state.dart';
import 'package:brick_scan/features/capture/presentation/live_outline.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/card_layout.dart';
import 'package:brick_scan/features/documents/domain/page_corners.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:brick_scan/features/capture/presentation/capture_state.dart';

part 'capture_camera.dart';
part 'capture_controller.g.dart';
part 'capture_session.dart';
part 'made_documents.dart';

typedef CaptureTarget = ({String? folderId, String? documentId});

@riverpod
class CaptureController extends _$CaptureController
    with _CameraControls, _Store, _Session, _MadeDocuments {
  @override
  CaptureState build(CaptureTarget target) {
    ref.watch(pageCameraProvider);
    return CaptureState(
      folderId: target.folderId,
      documentId: target.documentId,
    );
  }

  static const autoRunLimit = 20;

  int _run = 0;
  ({OutlineView view, CaptureHint? hint, TitleFor titleFor, PageSize paper})?
  _seen;

  Future<void> start() async {
    final settings = await ref.read(captureSettingsControllerProvider.future);
    final pending = await ref.read(captureRepositoryProvider).pending();
    if (pending case Ok(value: final pages) when pages.isNotEmpty) {
      state = state.copyWith(
        items: [for (final page in pages) TrayItem.pending(page)],
        folderId: state.documentId == null
            ? pages.first.folderId
            : state.folderId,
      );
    }
    state = state.copyWith(
      note: !settings.introduced
          ? CaptureNote.intro
          : settings.guide == CaptureGuide.document
          ? null
          : CaptureNote.guideOn,
    );
    if (!settings.introduced) {
      unawaited(
        ref.read(captureSettingsControllerProvider.notifier).markIntroduced(),
      );
    }
    if (!await _camera.available()) {
      state = state.copyWith(phase: CapturePhase.unavailable);
      return;
    }
    final explained = await ref.read(cameraIntroStoreProvider).wasExplained();
    if (!explained) {
      state = state.copyWith(phase: CapturePhase.explaining);
      return;
    }
    await _open();
  }

  Future<void> continueAfterExplanation() async {
    await ref.read(cameraIntroStoreProvider).markExplained();
    await _open();
  }

  Future<void> pause() async {
    if (state.phase != CapturePhase.live) return;
    state = state.copyWith(
      phase: CapturePhase.paused,
      lit: false,
      zoom: state.zoomRange.home,
      focus: null,
      focusHeld: false,
    );
    await _camera.close();
  }

  Future<void> resume() async {
    if (state.phase == CapturePhase.paused ||
        state.phase == CapturePhase.denied) {
      await _open();
    }
  }

  void cover() {
    touched();
    state = state.copyWith(covered: state.covered + 1);
  }

  void uncover() {
    state = state.copyWith(covered: state.covered > 0 ? state.covered - 1 : 0);
    if (state.covered == 0) _lookAgain();
  }

  void touched() {
    _run = 0;
    if (state.autoPaused) state = state.copyWith(autoPaused: false);
  }

  void keepGoing() {
    touched();
    _lookAgain();
  }

  void dismissNote() => state = state.copyWith(note: null);

  void _lookAgain() {
    final seen = _seen;
    if (seen == null) return;
    unawaited(
      outlineChanged(seen.view, seen.hint, seen.titleFor, paper: seen.paper),
    );
  }

  Future<void> outlineChanged(
    OutlineView view,
    CaptureHint? hint,
    TitleFor titleFor, {
    PageSize paper = PageSize.a4,
  }) async {
    _seen = (view: view, hint: hint, titleFor: titleFor, paper: paper);
    if (hint == CaptureHint.dark) await _darkScene();
    final settings = ref.read(captureSettingsControllerProvider.notifier);
    if (view.status != OutlineStatus.steady ||
        !view.fresh ||
        !settings.current.autoCapture ||
        hint == CaptureHint.moveCloser ||
        state.autoPaused ||
        state.opened != null ||
        state.leftWithDocuments != null ||
        state.busy ||
        state.full) {
      return;
    }
    await _take(titleFor, paper);
    _run++;
    if (_run >= autoRunLimit) state = state.copyWith(autoPaused: true);
  }

  Future<void> capture(TitleFor titleFor, {PageSize paper = PageSize.a4}) {
    touched();
    return _take(titleFor, paper);
  }

  Future<void> _take(TitleFor titleFor, PageSize paper) async {
    if (state.storing || state.full || state.phase != CapturePhase.live) {
      return;
    }
    await commitRemoval();
    _codesFor = null;
    state = state.copyWith(
      storing: true,
      failure: null,
      note: null,
      codes: const [],
      shutters: state.shutters + 1,
    );
    final shot = await _camera.takePicture();
    switch (shot) {
      case ShotFailed():
        state = state.copyWith(
          storing: false,
          failure: const CaptureCameraStopped(),
        );
      case ShotTaken(:final path):
        ref.read(liveOutlineProvider.notifier).pageTaken();
        try {
          await _place(path, titleFor, paper);
        } finally {
          await _camera.forget(path);
        }
    }
  }

  Future<void> _place(String path, TitleFor titleFor, PageSize paper) async {
    final settings = ref.read(captureSettingsControllerProvider.notifier);
    final current = settings.current;
    final perCapture =
        current.session == SessionMode.perCapture && !state.addingToDocument;
    switch (current.guide) {
      case CaptureGuide.idCard:
        await _storeCardSide(path, titleFor, paper, perCapture: perCapture);
      case CaptureGuide.businessCard:
        await _storeBusinessCard(path, titleFor, perCapture: perCapture);
      case CaptureGuide.document || CaptureGuide.book:
        final facing = current.guide == CaptureGuide.book;
        await (perCapture
            ? _storeAsDocument(path, titleFor, facing: facing)
            : _store(path, facing: facing));
    }
  }

  Future<void> _store(String path, {required bool facing}) async {
    final retaking = state.retaking;
    final replaced = retaking == null
        ? null
        : state.items.elementAtOrNull(retaking);
    final replacing = replaced is PendingItem ? replaced.page.fileId : null;
    final stored = await _keep(path, replacing: replacing);
    if (stored case Ok(value: final page)) {
      final items = [...state.items];
      final item = TrayItem.pending(page, facing: facing);
      if (retaking != null && replacing != null) {
        items[retaking] = item;
      } else {
        items.add(item);
      }
      state = state.copyWith(
        items: items,
        storing: false,
        retaking: null,
        shot: _shot(page),
      );
      ref.invalidate(pendingCaptureCountProvider);
      unawaited(_lookForCodes(page.fileId));
    }
  }

  String? _codesFor;

  Future<void> _lookForCodes(String fileId) async {
    _codesFor = fileId;
    final found = await ref.read(captureRepositoryProvider).readCodes(fileId);
    if (_codesFor != fileId) return;
    if (found case Ok(value: final codes) when codes.isNotEmpty) {
      state = state.copyWith(codes: codes);
    }
  }
}
