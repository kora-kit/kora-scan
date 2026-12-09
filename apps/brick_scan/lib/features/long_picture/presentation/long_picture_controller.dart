import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_file_name.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/long_picture/data/long_picture_providers.dart';
import 'package:brick_scan/features/long_picture/domain/long_picture.dart';
import 'package:brick_scan/features/photo_save/data/photo_save_providers.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'long_picture_controller.freezed.dart';
part 'long_picture_controller.g.dart';

const _mimeType = 'image/jpeg';

enum LongPicturePhase { choosing, making, shared, saved }

@freezed
abstract class LongPictureState with _$LongPictureState {
  const factory({
    @Default(LongPicturePhase.choosing) LongPicturePhase phase,
    @Default(LongPictureWidth.standard) LongPictureWidth width,
    @Default(true) bool gap,
    List<String>? pageIds,
    int? ticket,
    LongPictureFailure? failure,
  }) = _LongPictureState;
}

@riverpod
class LongPictureController extends _$LongPictureController {
  @override
  LongPictureState build(String documentId) => const LongPictureState();

  bool get _idle => state.phase == LongPicturePhase.choosing;

  void setWidth(LongPictureWidth width) {
    if (_idle) state = state.copyWith(width: width, failure: null);
  }

  void setGap({required bool on}) {
    if (_idle) state = state.copyWith(gap: on, failure: null);
  }

  void setPages(List<String>? pageIds) {
    if (_idle) state = state.copyWith(pageIds: pageIds, failure: null);
  }

  Future<void> share(String title) => _make(title, (path) async {
    final outcome = await ref.read(exportTargetProvider).share([
      path,
    ], mimeType: _mimeType);
    state = state.copyWith(
      phase: outcome == ShareOutcome.sent
          ? LongPicturePhase.shared
          : LongPicturePhase.choosing,
    );
  });

  Future<void> saveToPhotos(String title) async {
    if (!_idle) return;
    final saver = ref.read(photoSaverProvider);
    if (!await saver.request()) {
      state = state.copyWith(failure: const LongPicturePhotosDenied());
      return;
    }
    await _make(title, (path) async {
      state = await saver.save(path, title: title)
          ? state.copyWith(phase: LongPicturePhase.saved)
          : state.copyWith(
              phase: LongPicturePhase.choosing,
              failure: const LongPictureNotSaved(),
            );
    });
  }

  Future<void> _make(
    String title,
    Future<void> Function(String path) hand,
  ) async {
    if (!_idle) return;
    final repository = ref.read(longPictureRepositoryProvider);
    final target = ref.read(exportTargetProvider);
    final ticket = await repository.newTicket();
    state = state.copyWith(
      phase: LongPicturePhase.making,
      ticket: ticket,
      failure: null,
    );
    final folder = await target.reserveFolder();
    try {
      final made = await repository.make(
        ticket: ticket,
        documentId: documentId,
        width: state.width,
        gap: state.gap,
        pageIds: state.pageIds,
        folder: folder,
        baseName: exportBaseName(title),
      );
      switch (made) {
        case Err(failure: LongPictureCancelled()):
          state = state.copyWith(phase: LongPicturePhase.choosing);
        case Err(:final failure):
          state = state.copyWith(
            phase: LongPicturePhase.choosing,
            failure: failure,
          );
        case Ok(:final value):
          await hand(value.path);
      }
    } finally {
      await target.release(folder);
    }
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != LongPicturePhase.making) return;
    await ref.read(longPictureRepositoryProvider).cancel(ticket);
  }
}
