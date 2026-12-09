import 'dart:ui';

import 'package:brick_scan/app/database_key_store.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/src/rust/api/engine.dart';
import 'package:flutter/widgets.dart' show basicLocaleListResolution;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'engine_providers.g.dart';

const _databaseFileName = 'brick_scan.db';

Duration? _never(int retryCount, Object error) => null;

@Riverpod(keepAlive: true)
DatabaseKeyStore databaseKeyStore(Ref ref) =>
    const SecureDatabaseKeyStore(FlutterSecureStorage());

@Riverpod(keepAlive: true, retry: _never)
Future<List<int>> databaseKey(Ref ref) =>
    ref.watch(databaseKeyStoreProvider).loadOrCreate();

@Riverpod(keepAlive: true, retry: _never)
Future<ScanEngine> scanEngine(Ref ref) async {
  final loadingKey = ref.watch(databaseKeyProvider.future);
  final directory = await getApplicationSupportDirectory();
  final key = await loadingKey;
  final engine = await ScanEngine.open(
    databasePath: '${directory.path}/$_databaseFileName',
    key: key,
  );
  final l10n = lookupAppLocalizations(
    basicLocaleListResolution(
      PlatformDispatcher.instance.locales,
      AppLocalizations.supportedLocales,
    ),
  );
  await engine.setPageWords(words: l10n.pageWords());
  return engine;
}
