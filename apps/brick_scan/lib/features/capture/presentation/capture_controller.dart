import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/data/capture_providers.dart';
import 'package:brick_scan/features/capture/domain/capture_failure.dart';
import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/domain/page_camera.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'capture_controller.freezed.dart';
part 'capture_controller.g.dart';

const maxCapturedPages = 200;

enum CapturePhase { starting, explaining, live, paused, denied, unavailable }

@freezed
abstract class CaptureState with _$CaptureState {
  const factory({
    @Default(CapturePhase.starting) CapturePhase phase,
    @Default([]) List<CapturedPage> pages,
    int? retaking,
    @Default(false) bool storing,
    CaptureFailure? failure,
    String? folderId,
  }) = _CaptureState;

  const new _();

  bool get full => retaking == null && pages.length >= maxCapturedPages;

  DateTime? get startedAt => pages.firstOrNull?.capturedAt;
}

@riverpod
class CaptureController extends _$CaptureController {
  @override
  CaptureState build(String? folderId) {
    ref.watch(pageCameraProvider);
    return CaptureState(folderId: folderId);
  }

  PageCamera get _camera => ref.read(pageCameraProvider);

  Future<void> start() async {
    final pending = await ref.read(captureRepositoryProvider).pending();
    if (pending case Ok(value: final pages) when pages.isNotEmpty) {
      state = state.copyWith(pages: pages, folderId: pages.first.folderId);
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

  Future<void> _open() async {
    final opening = await _camera.open();
    state = state.copyWith(
      phase: switch (opening) {
        CameraOpening.ready => CapturePhase.live,
        CameraOpening.denied => CapturePhase.denied,
        CameraOpening.unavailable => CapturePhase.unavailable,
      },
    );
  }

  Future<void> pause() async {
    if (state.phase != CapturePhase.live) return;
    state = state.copyWith(phase: CapturePhase.paused);
    await _camera.close();
  }

  Future<void> resume() async {
    if (state.phase == CapturePhase.paused) await _open();
  }

  Future<void> capture() async {
    if (state.storing || state.full || state.phase != CapturePhase.live) {
      return;
    }
    state = state.copyWith(storing: true, failure: null);
    final shot = await _camera.takePicture();
    switch (shot) {
      case ShotFailed():
        state = state.copyWith(
          storing: false,
          failure: const CaptureCameraStopped(),
        );
      case ShotTaken(:final path):
        try {
          await _store(path);
        } finally {
          await _camera.forget(path);
        }
    }
  }

  Future<void> _store(String path) async {
    final retaking = state.retaking;
    final replacing = retaking == null || retaking >= state.pages.length
        ? null
        : state.pages[retaking].fileId;
    final stored = await ref
        .read(captureRepositoryProvider)
        .store(path, folderId: state.folderId, replacing: replacing);
    switch (stored) {
      case Err(:final failure):
        state = state.copyWith(storing: false, failure: failure);
      case Ok(value: final page):
        final pages = [...state.pages];
        if (retaking != null && replacing != null) {
          pages[retaking] = page;
        } else {
          pages.add(page);
        }
        state = state.copyWith(pages: pages, storing: false, retaking: null);
    }
  }

  void retake(int index) => state = state.copyWith(retaking: index);

  void cancelRetake() => state = state.copyWith(retaking: null);

  Future<void> remove(int index) async {
    final page = state.pages[index];
    final result = await ref.read(captureRepositoryProvider).discard([
      page.fileId,
    ]);
    if (result case Err(:final failure)) {
      state = state.copyWith(failure: failure);
      return;
    }
    state = state.copyWith(
      pages: [...state.pages]..removeAt(index),
      retaking: null,
    );
  }

  Future<Result<String, CaptureFailure>> finish(String title) async {
    final result = await ref
        .read(captureRepositoryProvider)
        .finish(folderId: state.folderId, title: title, pages: state.pages);
    switch (result) {
      case Ok():
        state = state.copyWith(pages: const [], retaking: null);
        ref
          ..invalidate(folderDocumentsControllerProvider)
          ..invalidate(pendingCaptureCountProvider);
      case Err(:final failure):
        state = state.copyWith(failure: failure);
    }
    return result;
  }

  Future<void> discardAll() async {
    final ids = [for (final page in state.pages) page.fileId];
    if (ids.isNotEmpty) {
      await ref.read(captureRepositoryProvider).discard(ids);
    }
    state = state.copyWith(pages: const [], retaking: null);
    ref.invalidate(pendingCaptureCountProvider);
  }
}

@riverpod
Future<int> pendingCaptureCount(Ref ref) async =>
    switch (await ref.read(captureRepositoryProvider).pending()) {
      Ok(:final value) => value.length,
      Err() => 0,
    };
