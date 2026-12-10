import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/documents/presentation/document_controller.dart';
import 'package:kora_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:kora_scan/features/library/data/library_providers.dart';
import 'package:kora_scan/features/library/domain/library_failure.dart';
import 'package:kora_scan/features/library/domain/library_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_pin.g.dart';

typedef PinResult = Result<List<PinState>, LibraryFailure>;

@Riverpod(keepAlive: true)
class DocumentPins extends _$DocumentPins {
  @override
  void build() {}

  Future<PinResult> pin(String documentId, {required bool pinned}) => _settle(
    documentId,
    ref.read(libraryRepositoryProvider).pinDocuments([
      documentId,
    ], pinned: pinned),
  );

  Future<PinResult> restore(String documentId, List<PinState> previous) =>
      _settle(
        documentId,
        ref.read(libraryRepositoryProvider).restorePins(previous),
      );

  Future<PinResult> _settle(String documentId, Future<PinResult> call) async {
    final result = await call;
    ref
      ..invalidate(documentControllerProvider(documentId))
      ..invalidate(folderDocumentsControllerProvider);
    return result;
  }
}
