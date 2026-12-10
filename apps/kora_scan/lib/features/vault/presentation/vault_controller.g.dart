// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(VaultController)
final vaultControllerProvider = VaultControllerProvider._();

final class VaultControllerProvider
    extends
        $AsyncNotifierProvider<
          VaultController,
          Result<List<ScanFolder>, VaultFailure>
        > {
  VaultControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vaultControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vaultControllerHash();

  @$internal
  @override
  VaultController create() => VaultController();
}

String _$vaultControllerHash() => r'c0f6bc93662a8f783fd4d181d173624a61ee008c';

abstract class _$VaultController
    extends $AsyncNotifier<Result<List<ScanFolder>, VaultFailure>> {
  FutureOr<Result<List<ScanFolder>, VaultFailure>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<List<ScanFolder>, VaultFailure>>,
              Result<List<ScanFolder>, VaultFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<List<ScanFolder>, VaultFailure>>,
                Result<List<ScanFolder>, VaultFailure>
              >,
              AsyncValue<Result<List<ScanFolder>, VaultFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
