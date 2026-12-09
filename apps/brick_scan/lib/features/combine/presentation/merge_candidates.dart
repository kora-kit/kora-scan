import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/domain/combine_failure.dart';
import 'package:brick_scan/features/combine/domain/merge_plan.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/vault/data/vault_providers.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'merge_candidates.g.dart';

@riverpod
Future<Result<List<MergeGroup>, CombineFailure>> mergeCandidates(
  Ref ref,
) async {
  final folders = switch (await ref
      .watch(vaultRepositoryProvider)
      .listFolders()) {
    Ok(:final value) => value,
    Err() => null,
  };
  if (folders == null) return const Err(CombineListUnavailable());
  final documents = ref.watch(documentRepositoryProvider);
  final places = <({String? id, String? name})>[
    (id: null, name: null),
    for (final folder in folders) (id: folder.id, name: folder.name),
  ];
  final groups = <MergeGroup>[];
  for (final place in places) {
    final listed = switch (await documents.listDocuments(place.id)) {
      Ok(:final value) => value,
      Err() => null,
    };
    if (listed == null) return const Err(CombineListUnavailable());
    if (listed.isEmpty) continue;
    groups.add((folderId: place.id, folderName: place.name, documents: listed));
  }
  return Ok(groups);
}

@riverpod
Future<Set<String>?> mergeMatches(Ref ref, String query) async {
  final text = query.trim();
  if (text.isEmpty) return null;
  final found = await ref.watch(textRepositoryProvider).search(text);
  final candidates = await ref.watch(mergeCandidatesProvider.future);
  final lower = text.toLowerCase();
  return {
    if (found case Ok(:final value))
      for (final hit in value) hit.document.id,
    if (candidates case Ok(:final value))
      for (final group in value)
        for (final document in group.documents)
          if (document.title.toLowerCase().contains(lower)) document.id,
  };
}

@riverpod
Future<List<ScanFolder>> mergeFolders(Ref ref) async =>
    switch (await ref.watch(vaultRepositoryProvider).listFolders()) {
      Ok(:final value) => value,
      Err() => const [],
    };
