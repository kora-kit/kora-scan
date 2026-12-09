import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_file_name.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/photo_save/data/photo_save_providers.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pages_to_photos_controller.freezed.dart';
part 'pages_to_photos_controller.g.dart';

enum PagesToPhotosPhase { ready, working, saved, denied, notSaved }

@freezed
abstract class PagesToPhotosState with _$PagesToPhotosState {
  const factory({
    @Default(PagesToPhotosPhase.ready) PagesToPhotosPhase phase,
    @Default(0) int saved,
    int? ticket,
    ExportFailure? failure,
  }) = _PagesToPhotosState;
}

@riverpod
class PagesToPhotosController extends _$PagesToPhotosController {
  @override
  PagesToPhotosState build(String documentId) => const PagesToPhotosState();

  Future<void> save(String title) async {
    if (state.phase == PagesToPhotosPhase.working) return;
    final saver = ref.read(photoSaverProvider);
    state = const PagesToPhotosState(phase: PagesToPhotosPhase.working);
    if (!await saver.request()) {
      state = const PagesToPhotosState(phase: PagesToPhotosPhase.denied);
      return;
    }
    final repository = ref.read(exportRepositoryProvider);
    final target = ref.read(exportTargetProvider);
    final ticket = await repository.newTicket();
    state = state.copyWith(ticket: ticket);
    final folder = await target.reserveFolder();
    try {
      final made = await repository.exportImages(
        ticket: ticket,
        documentId: documentId,
        format: ImageFileFormat.jpeg,
        folder: folder,
        baseName: exportBaseName(title),
      );
      switch (made) {
        case Err(failure: ExportCancelled()):
          state = const PagesToPhotosState();
        case Err(:final failure):
          state = PagesToPhotosState(failure: failure);
        case Ok(:final value):
          var saved = 0;
          for (final path in value) {
            if (!await saver.save(path, title: title)) break;
            saved++;
          }
          state = PagesToPhotosState(
            phase: saved == value.length
                ? PagesToPhotosPhase.saved
                : PagesToPhotosPhase.notSaved,
            saved: saved,
          );
      }
    } finally {
      await target.release(folder);
    }
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != PagesToPhotosPhase.working) return;
    await ref.read(exportRepositoryProvider).cancel(ticket);
  }
}
