import 'package:brick_scan/app/database_key_store.dart';
import 'package:brick_scan/app/engine_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _BrokenKeyStore implements DatabaseKeyStore {
  int reads = 0;

  @override
  Future<List<int>> loadOrCreate() async {
    reads += 1;
    throw StateError('keystore');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a vault that cannot open reports the failure at once instead of '
      'waiting on retries', () async {
    final store = _BrokenKeyStore();
    final container = ProviderContainer(
      overrides: [databaseKeyStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    await expectLater(
      container.read(scanEngineProvider.future),
      throwsA(anything),
    );
    expect(container.read(scanEngineProvider).hasError, isTrue);
    expect(store.reads, 1);
  }, timeout: const Timeout(Duration(seconds: 5)));
}
