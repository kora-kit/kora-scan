import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_file_name.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/photo_save/data/photo_save_providers.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'documents_to_photos_controller.freezed.dart';
part 'documents_to_photos_controller.g.dart';

enum DocumentsToPhotosPhase { ready, working, saved, denied, notSaved }

typedef PhotoSource = ({String id, String title});

@freezed
abstract class DocumentsToPhotosState with _$DocumentsToPhotosState {
  const factory({
    @Default(DocumentsToPhotosPhase.ready) DocumentsToPhotosPhase phase,
    @Default(0) int index,
    @Default(0) int saved,
    int? ticket,
    ExportFailure? failure,
  }) = _DocumentsToPhotosState;
}

@riverpod
class DocumentsToPhotosController extends _$DocumentsToPhotosController {
  @override
  DocumentsToPhotosState build() => const DocumentsToPhotosState();

  Future<void> save(List<PhotoSource> documents) async {
    if (state.phase == DocumentsToPhotosPhase.working) return;
    final saver = ref.read(photoSaverProvider);
    final repository = ref.read(exportRepositoryProvider);
    final target = ref.read(exportTargetProvider);
    state = const DocumentsToPhotosState(phase: DocumentsToPhotosPhase.working);
    if (!await saver.request()) {
      if (!ref.mounted) return;
      state = const DocumentsToPhotosState(
        phase: DocumentsToPhotosPhase.denied,
      );
      return;
    }
    var saved = 0;
    for (final (index, document) in documents.indexed) {
      final ticket = await repository.newTicket();
      if (!ref.mounted) return;
      state = DocumentsToPhotosState(
        phase: DocumentsToPhotosPhase.working,
        index: index,
        saved: saved,
        ticket: ticket,
      );
      final folder = await target.reserveFolder();
      try {
        final made = await repository.exportImages(
          ticket: ticket,
          documentId: document.id,
          format: ImageFileFormat.jpeg,
          folder: folder,
          baseName: exportBaseName(document.title),
        );
        if (!ref.mounted) return;
        switch (made) {
          case Err(failure: ExportCancelled()):
            state = DocumentsToPhotosState(saved: saved);
            return;
          case Err(:final failure):
            state = DocumentsToPhotosState(saved: saved, failure: failure);
            return;
          case Ok(:final value):
            for (final path in value) {
              if (!await saver.save(path, title: document.title)) {
                if (!ref.mounted) return;
                state = DocumentsToPhotosState(
                  phase: DocumentsToPhotosPhase.notSaved,
                  saved: saved,
                );
                return;
              }
              saved++;
            }
        }
      } finally {
        await target.release(folder);
      }
    }
    if (!ref.mounted) return;
    state = DocumentsToPhotosState(
      phase: DocumentsToPhotosPhase.saved,
      saved: saved,
    );
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != DocumentsToPhotosPhase.working) return;
    await ref.read(exportRepositoryProvider).cancel(ticket);
  }
}
