import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/capture/presentation/capture_settings_controller.dart';
import 'package:brick_scan/features/document_view/domain/title_rules.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/card_layout.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/library/data/library_providers.dart';
import 'package:brick_scan/features/library/domain/library_failure.dart';
import 'package:brick_scan/features/trash/data/trash_providers.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'save_scan.freezed.dart';
part 'save_scan.g.dart';

enum SaveFormat { pdf, pictures }

@freezed
abstract class SaveScanState with _$SaveScanState {
  const factory({
    @Default(<String, String>{}) Map<String, String> titles,
    @Default(SaveFormat.pdf) SaveFormat format,
    @Default(false) bool busy,
    @Default(<String, DocumentFailure>{}) Map<String, DocumentFailure> failures,
  }) = _SaveScanState;

  const new _();

  bool get valid => titles.values.every((title) => titleProblem(title) == null);
}

List<String> scanIds(String joined) => [
  for (final id in joined.split(','))
    if (id.isNotEmpty) id,
];

@riverpod
class SaveScan extends _$SaveScan {
  @override
  SaveScanState build(String documentIds) => const SaveScanState();

  List<String> get _ids => scanIds(documentIds);

  void retitle(String id, String title) => state = state.copyWith(
    titles: {...state.titles, id: title},
    failures: {...state.failures}..remove(id),
  );

  void chooseFormat(SaveFormat format) =>
      state = state.copyWith(format: format);

  Future<List<ScanDocument>?> save() async {
    if (state.busy || !state.valid) return null;
    state = state.copyWith(busy: true);
    final documents = ref.read(documentRepositoryProvider);
    final failures = <String, DocumentFailure>{};
    final saved = <ScanDocument>[];
    for (final id in _ids) {
      final current = await documents.getDocument(id);
      final wanted = state.titles[id]?.trim();
      switch (current) {
        case Err(:final failure):
          failures[id] = failure;
        case Ok(:final value)
            when wanted == null || wanted == value.document.title:
          saved.add(value.document);
        case Ok():
          switch (await documents.renameDocument(id, wanted ?? '')) {
            case Ok(:final value):
              saved.add(value);
            case Err(:final failure):
              failures[id] = failure;
          }
      }
    }
    _refresh();
    if (failures.isEmpty) {
      final exports = ref.read(exportPreferencesProvider);
      await exports.write(switch (state.format) {
        SaveFormat.pdf => ExportFormat.pdf,
        SaveFormat.pictures => ExportFormat.images,
      }, (await exports.read())?.paper);
    }
    state = state.copyWith(busy: false, failures: failures);
    return failures.isEmpty ? saved : null;
  }

  Future<LibraryFailure?> moveTo(String? folderId) async {
    final moved = await ref
        .read(libraryRepositoryProvider)
        .moveDocuments(_ids, folderId);
    _refresh();
    return switch (moved) {
      Ok() => null,
      Err(:final failure) => failure,
    };
  }

  Future<DocumentFailure?> setCardLayout(
    String id,
    CardLayout layout, {
    required PageSize paper,
  }) async {
    final changed = await ref
        .read(documentRepositoryProvider)
        .setCardLayout(id, layout, paper: paper);
    if (changed case Err(:final failure)) return failure;
    await ref.read(captureSettingsControllerProvider.future);
    await ref
        .read(captureSettingsControllerProvider.notifier)
        .setCardLayout(layout);
    await ref.read(editHistoryProvider(id).notifier).changed();
    return null;
  }

  Future<void> discard() async {
    if (state.busy) return;
    state = state.copyWith(busy: true);
    final documents = ref.read(documentRepositoryProvider);
    final trash = ref.read(trashRepositoryProvider);
    for (final id in _ids) {
      if (await documents.deleteDocument(id) case Ok()) {
        await trash.remove(id);
      }
    }
    ref.invalidate(folderDocumentsControllerProvider);
    state = state.copyWith(busy: false);
  }

  void _refresh() {
    for (final id in _ids) {
      ref.invalidate(documentControllerProvider(id));
    }
    ref.invalidate(folderDocumentsControllerProvider);
  }
}
