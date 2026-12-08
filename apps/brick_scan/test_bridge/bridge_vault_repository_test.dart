import 'dart:io';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/vault/data/bridge_vault_repository.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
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
      isA<VaultInvalidName>(),
    );
    final wrongKey = await repository(2).listFolders();
    expect(
      (wrongKey as Err<List<ScanFolder>, VaultFailure>).failure,
      isA<VaultLocked>(),
    );
  });
}
