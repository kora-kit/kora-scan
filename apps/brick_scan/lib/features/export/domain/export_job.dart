import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_failure.dart';
import 'package:brick_scan/features/export/domain/export_file_name.dart';
import 'package:brick_scan/features/export/domain/export_options.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_repository.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/domain/text_repository.dart';

enum ExportJobStep { pages, reading }

typedef ExportJobItem = ({String id, String title});

typedef ExportJobStepReport = void Function(
  ExportJobStep step,
  int done,
  int total,
  int document,
);

typedef MadeFiles = ({List<String> paths, String mimeType, int? smallest});

class ExportJob {
  new({
    required this.repository,
    required this.texts,
    required this.folder,
    required this.options,
    required this.paper,
    required this.pageMarker,
    required this.onStep,
  });

  final ExportRepository repository;
  final TextRepository texts;
  final String folder;
  final ExportOptions options;
  final ExportPaper paper;
  final String pageMarker;
  final ExportJobStepReport onStep;

  bool _cancelled = false;
  Future<void> Function()? _stop;

  Future<void> cancel() async {
    _cancelled = true;
    await _stop?.call();
  }

  Future<Result<MadeFiles, ExportFailure>> make(
    List<ExportJobItem> items,
  ) async {
    final paths = <String>[];
    int? smallest;
    final names = <String>{};
    for (final (index, item) in items.indexed) {
      if (_cancelled) return const Err(ExportCancelled());
      if (options.format.needsText && !options.exportWhatIsReady) {
        final read = await _read(item.id, index + 1);
        if (read != null) return Err(read);
      }
      final base = _unique(
        items.length == 1
            ? chosenBaseName(options.fileName, item.title)
            : exportBaseName(item.title),
        names,
      );
      final made = await _one(item.id, base, index + 1);
      switch (made) {
        case Err(:final failure):
          return Err(failure);
        case Ok(:final value):
          paths.addAll(value.paths);
          if (value.over != null) smallest = value.over;
      }
    }
    return Ok((paths: paths, mimeType: _mimeType, smallest: smallest));
  }

  String get _mimeType => switch (options.format) {
    ExportFormat.pdf => pdfMimeType,
    ExportFormat.images => options.imageFormat.mimeType,
    ExportFormat.text => TextFileKind.plain.mimeType,
    ExportFormat.word => TextFileKind.word.mimeType,
  };

  String _unique(String base, Set<String> taken) {
    var name = base;
    for (var n = 2; !taken.add(name); n++) {
      name = '$base $n';
    }
    return name;
  }

  Future<ExportFailure?> _read(String documentId, int document) async {
    final ticket = await texts.newTicket();
    _stop = () => texts.cancel(ticket);
    final watching = texts
        .watch(ticket)
        .listen(
          (step) =>
              onStep(ExportJobStep.reading, step.done, step.total, document),
        );
    final result = await texts.recognise(
      ticket: ticket,
      documentId: documentId,
      stoppedToo: true,
    );
    unawaited(watching.cancel());
    return switch (result) {
      Ok() => null,
      Err(failure: TextCancelled()) => const ExportCancelled(),
      Err(failure: TextBusy()) => const ExportBusy(),
      Err(failure: TextDocumentMissing()) => const ExportDocumentMissing(),
      Err() => null,
    };
  }

  Future<Result<({List<String> paths, int? over}), ExportFailure>> _one(
    String documentId,
    String base,
    int document,
  ) async {
    final ticket = await repository.newTicket();
    _stop = () => repository.cancel(ticket);
    if (_cancelled) await repository.cancel(ticket);
    final watching = repository
        .watch(ticket)
        .listen(
          (step) =>
              onStep(ExportJobStep.pages, step.done, step.total, document),
        );
    try {
      return await _write(ticket, documentId, base);
    } finally {
      unawaited(watching.cancel());
    }
  }

  Future<Result<({List<String> paths, int? over}), ExportFailure>> _write(
    int ticket,
    String documentId,
    String base,
  ) async {
    switch (options.format) {
      case ExportFormat.pdf:
        final path = '$folder/$base.pdf';
        final made = await repository.exportPdf(
          ticket: ticket,
          documentId: documentId,
          paper: paper,
          destination: path,
          targetBytes: options.targetBytes,
          password: options.password,
          watermark: options.watermark,
          markings: options.markings,
          textLayer: options.textLayer,
        );
        return switch (made) {
          Ok(:final value) => Ok((
            paths: [path],
            over: value.overTarget ? value.byteSize : null,
          )),
          Err(:final failure) => Err(failure),
        };
      case ExportFormat.images:
        final made = await repository.exportImages(
          ticket: ticket,
          documentId: documentId,
          format: options.imageFormat,
          folder: folder,
          baseName: base,
          pageIds: options.pageIds,
        );
        return switch (made) {
          Ok(:final value) => Ok((paths: value, over: null)),
          Err(:final failure) => Err(failure),
        };
      case ExportFormat.text || ExportFormat.word:
        final kind = options.format == ExportFormat.word
            ? TextFileKind.word
            : TextFileKind.plain;
        final path = '$folder/$base.${kind.extension}';
        final made = await repository.exportText(
          ticket: ticket,
          documentId: documentId,
          kind: kind,
          destination: path,
          pageMarker: pageMarker,
          withImages: options.wordPictures,
        );
        return switch (made) {
          Ok() => Ok((paths: [path], over: null)),
          Err(:final failure) => Err(failure),
        };
    }
  }
}
