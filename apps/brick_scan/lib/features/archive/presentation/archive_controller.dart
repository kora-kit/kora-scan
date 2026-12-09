import 'dart:async';

import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/archive/data/archive_providers.dart';
import 'package:brick_scan/features/archive/domain/archive_failure.dart';
import 'package:brick_scan/features/archive/domain/archive_repository.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_file_name.dart';
import 'package:brick_scan/features/sign/presentation/signature_library.dart';
import 'package:brick_scan/features/trash/presentation/trash_controller.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'archive_controller.g.dart';

sealed class ArchiveState {
  const new();
}

final class ArchiveIdle extends ArchiveState {
  const new({this.failure});

  final ArchiveFailure? failure;
}

final class ArchiveWorking extends ArchiveState {
  const new({
    required this.importing,
    required this.ticket,
    this.done = 0,
    this.total = 0,
    this.cancelling = false,
  });

  final bool importing;
  final int ticket;
  final int done;
  final int total;
  final bool cancelling;
}

final class ArchiveReview extends ArchiveState {
  const new({required this.path, required this.contents});

  final String path;
  final ArchiveContents contents;
}

final class ArchiveExported extends ArchiveState {
  const new(this.counts);

  final ArchiveCounts counts;
}

final class ArchiveImported extends ArchiveState {
  const new(this.report);

  final ArchiveImportReport report;
}

typedef ArchiveName = String Function(DateTime at);

@Riverpod(keepAlive: true)
class ArchiveController extends _$ArchiveController {
  @override
  ArchiveState build() => const ArchiveIdle();

  bool get _busy => state is ArchiveWorking;

  Future<void> export(ArchiveScope scope, ArchiveName name) async {
    if (_busy) return;
    final repository = ref.read(archiveRepositoryProvider);
    final target = ref.read(exportTargetProvider);
    final ticket = await repository.newTicket();
    state = ArchiveWorking(importing: false, ticket: ticket);
    final folder = await target.reserveFolder();
    final watching = _watch(ticket);
    try {
      final path =
          '$folder/${exportBaseName(name(ref.read(clockProvider)()))}.$archiveExtension';
      final result = await repository.export(
        ticket: ticket,
        scope: scope,
        destination: path,
      );
      unawaited(watching.cancel());
      switch (result) {
        case Ok(:final value):
          await target.share([path], mimeType: archiveMimeType);
          state = ArchiveExported(value);
        case Err(failure: ArchiveCancelled()):
          state = const ArchiveIdle();
        case Err(:final failure):
          state = ArchiveIdle(failure: failure);
      }
    } finally {
      unawaited(watching.cancel());
      await target.release(folder);
    }
  }

  Future<void> choose() async {
    if (_busy) return;
    final source = ref.read(archiveFileSourceProvider);
    final path = await source.pickArchive();
    if (path == null) return;
    final inspected = await ref.read(archiveRepositoryProvider).inspect(path);
    switch (inspected) {
      case Ok(:final value):
        state = ArchiveReview(path: path, contents: value);
      case Err(:final failure):
        await source.discardPicked();
        state = ArchiveIdle(failure: failure);
    }
  }

  Future<void> confirmImport() async {
    final review = state;
    if (review is! ArchiveReview) return;
    final repository = ref.read(archiveRepositoryProvider);
    final ticket = await repository.newTicket();
    state = ArchiveWorking(importing: true, ticket: ticket);
    final watching = _watch(ticket);
    try {
      final result = await repository.import(ticket: ticket, path: review.path);
      state = switch (result) {
        Ok(:final value) => ArchiveImported(value),
        Err(:final failure) => ArchiveIdle(failure: failure),
      };
      ref
        ..invalidate(vaultControllerProvider)
        ..invalidate(folderDocumentsControllerProvider)
        ..invalidate(signatureLibraryProvider)
        ..invalidate(trashControllerProvider);
    } finally {
      unawaited(watching.cancel());
      await ref.read(archiveFileSourceProvider).discardPicked();
    }
  }

  Future<void> cancel() async {
    final working = state;
    if (working is! ArchiveWorking || working.cancelling) return;
    state = ArchiveWorking(
      importing: working.importing,
      ticket: working.ticket,
      done: working.done,
      total: working.total,
      cancelling: true,
    );
    await ref.read(archiveRepositoryProvider).cancel(working.ticket);
  }

  Future<void> dismiss() async {
    if (_busy) return;
    if (state is ArchiveReview) {
      await ref.read(archiveFileSourceProvider).discardPicked();
    }
    state = const ArchiveIdle();
  }

  StreamSubscription<ArchiveProgress> _watch(int ticket) =>
      ref.read(archiveRepositoryProvider).watch(ticket).listen((step) {
        final working = state;
        if (working is ArchiveWorking && working.ticket == ticket) {
          state = ArchiveWorking(
            importing: working.importing,
            ticket: ticket,
            done: step.done,
            total: step.total,
            cancelling: working.cancelling,
          );
        }
      });
}
