import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/documents/domain/scan_document.dart';
import 'package:kora_scan/features/library/domain/library_entries.dart';
import 'package:kora_scan/features/library/domain/library_scope.dart';
import 'package:kora_scan/features/library/presentation/library_controllers.dart';

List<ScanDocument> selectedDocuments(
  WidgetRef ref,
  Set<String> ids, {
  LibraryScope scope = const LibraryScope.every(),
}) {
  final shown = [
    for (final id in visibleDocumentIds(ref, scope))
      if (ids.contains(id)) id,
  ];
  final place = {for (final (index, id) in shown.indexed) id: index};
  final all = ref.read(libraryDocumentsProvider(const LibraryScope.every()));
  final found = switch (all) {
    AsyncData(value: Ok(:final value)) => [
      for (final document in value)
        if (ids.contains(document.id)) document,
    ],
    _ => const <ScanDocument>[],
  };
  return [
      for (final document in found)
        if (place.containsKey(document.id)) document,
    ]
    ..sort((a, b) => place[a.id]!.compareTo(place[b.id]!))
    ..addAll([
      for (final document in found)
        if (!place.containsKey(document.id)) document,
    ]);
}

List<String> visibleDocumentIds(WidgetRef ref, LibraryScope scope) =>
    switch (ref.read(libraryEntriesProvider(scope))) {
      AsyncData(value: Ok(:final value)) => [
        for (final entry in value)
          if (entry is DocumentEntry) entry.document.id,
      ],
      _ => const <String>[],
    };
