import 'package:kora_scan/app/engine_providers.dart';
import 'package:kora_scan/features/vault/data/bridge_vault_repository.dart';
import 'package:kora_scan/features/vault/domain/vault_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'vault_providers.g.dart';

@Riverpod(keepAlive: true)
VaultRepository vaultRepository(Ref ref) =>
    BridgeVaultRepository(() => ref.read(scanEngineProvider.future));
