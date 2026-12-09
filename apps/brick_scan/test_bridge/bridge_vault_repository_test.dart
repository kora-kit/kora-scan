import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/data/bridge_vault_repository.dart';
import 'package:brick_scan/features/vault/domain/folder_documents.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/domain/vault_repository.dart';
import 'package:brick_scan/src/rust/api/engine.dart' show ScanEngine;
import 'package:brick_scan/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

String _libraryPath() {
  final name = Platform.isMacOS
      ? 'libbrick_scan_domain.dylib'
      : Platform.isWindows
      ? 'brick_scan_domain.dll'
      : 'libbrick_scan_domain.so';
  return '../../target/debug/$name';
}

void main() {
  late Directory directory;

  setUpAll(() async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() => directory = Directory.systemTemp.createTempSync('brick_scan'));

  tearDown(() => directory.deleteSync(recursive: true));

  BridgeVaultRepository repository(int keyByte) => BridgeVaultRepository(
    () => ScanEngine.open(
      databasePath: '${directory.path}/scan.db',
      key: List.filled(32, keyByte),
    ),
  );

  test(
    'folders created through the bridge are listed after reopening',
    () async {
      final created = await repository(1).createFolder('Receipts');
      expect(created, isA<Ok<ScanFolder, VaultFailure>>());
      final listed = await repository(1).listFolders();
      final names = (listed as Ok<List<ScanFolder>, VaultFailure>).value.map(
        (folder) => folder.name,
      );
      expect(names, ['Receipts']);
    },
  );

  test('engine failures arrive as typed failures, never exceptions', () async {
    await repository(1).createFolder('Receipts');
    final duplicate = await repository(1).createFolder('receipts');
    expect(
      (duplicate as Err<ScanFolder, VaultFailure>).failure,
      isA<VaultNameTaken>(),
    );
    final wrongKey = await repository(2).listFolders();
    expect(
      (wrongKey as Err<List<ScanFolder>, VaultFailure>).failure,
      isA<VaultLocked>(),
    );
  });

  test('a rename and a delete through the bridge persist', () async {
    final receipts = await repository(1).createFolder('Receipts');
    final taxes = await repository(1).createFolder('Taxes');
    final receiptsId = (receipts as Ok<ScanFolder, VaultFailure>).value.id;
    final taxesId = (taxes as Ok<ScanFolder, VaultFailure>).value.id;
    await repository(1).renameFolder(receiptsId, 'Bills');
    await repository(1).deleteFolder(taxesId, FolderDocuments.delete);
    final listed = await repository(1).listFolders();
    final names = (listed as Ok<List<ScanFolder>, VaultFailure>).value.map(
      (folder) => folder.name,
    );
    expect(names, ['Bills']);
  });

  test('a missing folder arrives as not found for rename and delete', () async {
    final created = await repository(1).createFolder('Receipts');
    final id = (created as Ok<ScanFolder, VaultFailure>).value.id;
    await repository(1).deleteFolder(id, FolderDocuments.moveOut);
    final renamed = await repository(1).renameFolder(id, 'Bills');
    expect(
      (renamed as Err<ScanFolder, VaultFailure>).failure,
      isA<VaultFolderNotFound>(),
    );
    final deleted = await repository(1)
        .deleteFolder(id, FolderDocuments.moveOut);
    expect(
      (deleted as Err<void, VaultFailure>).failure,
      isA<VaultFolderNotFound>(),
    );
  });

  test('a folder made inside another can move and keeps its parent', () async {
    final repo = repository(1);
    final home =
        (await repo.createFolder('Home') as Ok<ScanFolder, VaultFailure>).value;
    final bills = (await repo.createFolder(
      'Bills',
      parentId: home.id,
    ) as Ok<ScanFolder, VaultFailure>).value;
    expect(bills.parentId, home.id);
    expect(bills.depth, 2);
    final into = await repo.moveFolder(home.id, bills.id);
    expect(
      (into as Err<MovedFolder, VaultFailure>).failure,
      isA<VaultIntoItself>(),
    );
    final moved = await repo.moveFolder(bills.id, null);
    final value = (moved as Ok<MovedFolder, VaultFailure>).value;
    expect(value.previousParentId, home.id);
    expect(value.folder.parentId, isNull);
  });
}
