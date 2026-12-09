import 'package:brick_scan/app/database_key_store.dart';
import 'package:brick_scan/src/rust/api/engine.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'engine_providers.g.dart';

const _databaseFileName = 'brick_scan.db';

@Riverpod(keepAlive: true)
DatabaseKeyStore databaseKeyStore(Ref ref) =>
    const SecureDatabaseKeyStore(FlutterSecureStorage());

@Riverpod(keepAlive: true)
Future<List<int>> databaseKey(Ref ref) =>
    ref.watch(databaseKeyStoreProvider).loadOrCreate();

@Riverpod(keepAlive: true)
Future<ScanEngine> scanEngine(Ref ref) async {
  final loadingKey = ref.watch(databaseKeyProvider.future);
  final directory = await getApplicationSupportDirectory();
  final key = await loadingKey;
  return await ScanEngine.open(
    databasePath: '${directory.path}/$_databaseFileName',
    key: key,
  );
}
