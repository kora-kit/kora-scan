import 'package:brick_scan/features/vault/domain/scan_folder.dart';

const maxFolderNameLength = 80;

enum FolderNameProblem { empty, tooLong, taken }

FolderNameProblem? folderNameProblem(
  String name,
  Iterable<ScanFolder> folders, {
  String? exceptId,
  String? parentId,
}) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return FolderNameProblem.empty;
  if (trimmed.runes.length > maxFolderNameLength) {
    return FolderNameProblem.tooLong;
  }
  final folded = trimmed.toLowerCase();
  final taken = folders.any(
    (folder) =>
        folder.id != exceptId &&
        folder.parentId == parentId &&
        folder.name.toLowerCase() == folded,
  );
  return taken ? FolderNameProblem.taken : null;
}
