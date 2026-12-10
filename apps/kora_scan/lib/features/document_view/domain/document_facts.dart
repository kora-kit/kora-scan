import 'package:freezed_annotation/freezed_annotation.dart';

part 'document_facts.freezed.dart';

@freezed
abstract class DocumentFacts with _$DocumentFacts {
  const factory({
    required DateTime createdAt,
    required DateTime changedAt,
    required bool importedPdf,
    required int storedBytes,
    required List<String> languages,
    required List<String> supportedLanguages,
    required String? recogniserVersion,
    required int markings,
  }) = _DocumentFacts;
}
