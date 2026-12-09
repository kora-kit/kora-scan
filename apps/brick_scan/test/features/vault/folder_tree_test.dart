import 'package:brick_scan/features/vault/domain/folder_tree.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:flutter_test/flutter_test.dart';

List<ScanFolder> _chain(int levels) => [
  for (var i = 0; i < levels; i++)
    ScanFolder(
      id: 'f$i',
      name: 'Level $i',
      createdAt: DateTime.utc(2026),
      parentId: i == 0 ? null : 'f${i - 1}',
    ),
];

void main() {
  test('the deepest folder cannot hold another folder', () {
    final tree = FolderTree(_chain(maxFolderDepth));
    expect(tree.canHoldSubfolder(tree.byId('f0')!), isTrue);
    expect(
      tree.canHoldSubfolder(tree.byId('f${maxFolderDepth - 1}')!),
      isFalse,
    );
  });

  test('a move into its own branch or past the limit is refused', () {
    final folders = [
      ..._chain(maxFolderDepth - 1),
      ScanFolder(id: 'x', name: 'X', createdAt: DateTime.utc(2026)),
      ScanFolder(
        id: 'y',
        name: 'Y',
        createdAt: DateTime.utc(2026),
        parentId: 'x',
      ),
    ];
    final tree = FolderTree(folders);
    final root = tree.byId('f0')!;
    expect(tree.moveProblem(root, 'f2'), isA<VaultIntoItself>());
    expect(
      tree.moveProblem(tree.byId('x')!, 'f${maxFolderDepth - 2}'),
      isA<VaultTooDeep>(),
    );
    expect(tree.moveProblem(tree.byId('y')!, null), isNull);
  });

  test('counts include every folder below', () {
    final tree = FolderTree(_chain(3));
    final counts = tree.countsWithin({'f0': 1, 'f2': 2, null: 5});
    expect(counts, {'f0': 3, 'f1': 2, 'f2': 2});
  });
}
