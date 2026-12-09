// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(exportRepository)
final exportRepositoryProvider = ExportRepositoryProvider._();

final class ExportRepositoryProvider
    extends
        $FunctionalProvider<
          ExportRepository,
          ExportRepository,
          ExportRepository
        >
    with $Provider<ExportRepository> {
  ExportRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exportRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exportRepositoryHash();

  @$internal
  @override
  $ProviderElement<ExportRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExportRepository create(Ref ref) {
    return exportRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportRepository>(value),
    );
  }
}

String _$exportRepositoryHash() => r'0b81e210d7d4d45d678bec93ed272899d3263abe';

@ProviderFor(exportTarget)
final exportTargetProvider = ExportTargetProvider._();

final class ExportTargetProvider
    extends $FunctionalProvider<ExportTarget, ExportTarget, ExportTarget>
    with $Provider<ExportTarget> {
  ExportTargetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exportTargetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exportTargetHash();

  @$internal
  @override
  $ProviderElement<ExportTarget> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExportTarget create(Ref ref) {
    return exportTarget(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportTarget value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportTarget>(value),
    );
  }
}

String _$exportTargetHash() => r'3343b53e8554620b896b531544d7f4a1bdbabdbb';
