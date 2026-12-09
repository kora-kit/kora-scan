import 'dart:async';

import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/incoming/data/incoming_providers.dart';
import 'package:brick_scan/features/incoming/domain/incoming_failure.dart';
import 'package:brick_scan/features/incoming/domain/incoming_files.dart';
import 'package:brick_scan/features/lock/presentation/lock_controller.dart';
import 'package:brick_scan/features/pdf_import/data/pdf_import_providers.dart';
import 'package:brick_scan/features/pdf_import/domain/pdf_title.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'incoming_import.g.dart';

class IncomingResult {
  const new({
    this.pictureDocumentId,
    this.pdfDocumentIds = const [],
    this.failure,
  });

  final String? pictureDocumentId;
  final List<String> pdfDocumentIds;
  final IncomingFailure? failure;

  List<String> get documentIds => [?pictureDocumentId, ...pdfDocumentIds];
}

String _noTitle(DateTime at, int pages) => '';

@Riverpod(keepAlive: true)
class IncomingImport extends _$IncomingImport {
  StreamSubscription<IncomingBatch>? _arrivals;
  Future<void> _last = Future.value();
  TitleFor _titleFor = _noTitle;
  String _untitledPdf = '';

  @override
  IncomingResult? build() {
    ref.onDispose(() => _arrivals?.cancel());
    return null;
  }

  Future<void> get settled => _last;

  IncomingResult? get result => state;

  void start({required TitleFor titleFor, required String untitledPdf}) {
    _titleFor = titleFor;
    _untitledPdf = untitledPdf;
    if (_arrivals != null) return;
    final incoming = ref.read(incomingFilesProvider);
    _arrivals = incoming.batches.listen(_enqueue);
    unawaited(
      incoming.initial().then((batch) {
        if (batch != null) _enqueue(batch);
      }),
    );
  }

  void _enqueue(IncomingBatch batch) {
    _last = _last.then((_) => _handle(batch));
  }

  Future<void> _handle(IncomingBatch batch) async {
    try {
      final result = await _import(batch);
      if (result != null && ref.mounted) state = result;
    } on Exception {
      if (ref.mounted) {
        state = const IncomingResult(
          failure: IncomingNotAccepted(IncomingRefusal.unreadable),
        );
      }
    } finally {
      await ref.read(incomingFilesProvider).discard(batch);
    }
  }

  Future<IncomingResult?> _import(IncomingBatch batch) async {
    if (batch.items.isEmpty) return null;
    final files = <IncomingFile>[];
    for (final item in batch.items) {
      switch (item) {
        case IncomingRefused(:final refusal):
          return IncomingResult(failure: IncomingNotAccepted(refusal));
        case IncomingFile():
          files.add(item);
      }
    }
    final pictures = [
      for (final file in files)
        if (file.kind == IncomingKind.picture) file.path,
    ];
    if (pictures.length > maxIncomingPictures) {
      return const IncomingResult(
        failure: IncomingNotAccepted(IncomingRefusal.tooMany),
      );
    }
    await _unlocked();
    final vault = await ref.read(vaultRepositoryProvider).listFolders();
    if (vault case Err(:final failure)) {
      return IncomingResult(failure: IncomingVaultFailed(failure));
    }
    String? pictureDocumentId;
    final pdfDocumentIds = <String>[];
    IncomingFailure? failure;
    if (pictures.isNotEmpty) {
      final made = await ref
          .read(documentRepositoryProvider)
          .createFromImages(
            folderId: null,
            title: _titleFor(ref.read(clockProvider)(), pictures.length),
            imagePaths: pictures,
          );
      switch (made) {
        case Ok(:final value):
          pictureDocumentId = value.id;
        case Err(failure: final refused):
          failure = IncomingPicturesFailed(refused);
      }
    }
    for (final file in files) {
      if (failure != null) break;
      if (file.kind != IncomingKind.pdf) continue;
      final made = await ref
          .read(pdfImportRepositoryProvider)
          .importPdf(
            path: file.path,
            folderId: null,
            title: pdfTitle(file.name, _untitledPdf),
          );
      switch (made) {
        case Ok(:final value):
          pdfDocumentIds.add(value.id);
        case Err(failure: final refused):
          failure = IncomingPdfFailed(refused);
      }
    }
    if (pictureDocumentId != null || pdfDocumentIds.isNotEmpty) {
      ref.invalidate(folderDocumentsControllerProvider);
      unawaited(ref.read(textQueueProvider.notifier).resumePending());
    }
    return IncomingResult(
      pictureDocumentId: pictureDocumentId,
      pdfDocumentIds: pdfDocumentIds,
      failure: failure,
    );
  }

  Future<void> _unlocked() {
    final open = Completer<void>();
    final watching = ref.listen(lockControllerProvider, (_, lock) {
      if (!lock.hidesContent && !open.isCompleted) open.complete();
    }, fireImmediately: true);
    return open.future.whenComplete(watching.close);
  }
}
