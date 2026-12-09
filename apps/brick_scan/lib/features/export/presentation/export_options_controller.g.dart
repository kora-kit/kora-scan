// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_options_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ExportOptionsController)
final exportOptionsControllerProvider = ExportOptionsControllerFamily._();

final class ExportOptionsControllerProvider
    extends $NotifierProvider<ExportOptionsController, ExportOptions> {
  ExportOptionsControllerProvider._({
    required ExportOptionsControllerFamily super.from,
    required ExportSeed super.argument,
  }) : super(
         retry: null,
         name: r'exportOptionsControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$exportOptionsControllerHash();

  @override
  String toString() {
    return r'exportOptionsControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ExportOptionsController create() => ExportOptionsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportOptions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportOptions>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ExportOptionsControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$exportOptionsControllerHash() =>
    r'810574a1e637a2d4cd7546c89ffe18befa972a69';

final class ExportOptionsControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ExportOptionsController,
          ExportOptions,
          ExportOptions,
          ExportOptions,
          ExportSeed
        > {
  ExportOptionsControllerFamily._()
    : super(
        retry: null,
        name: r'exportOptionsControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ExportOptionsControllerProvider call(ExportSeed seed) =>
      ExportOptionsControllerProvider._(argument: seed, from: this);

  @override
  String toString() => r'exportOptionsControllerProvider';
}

abstract class _$ExportOptionsController extends $Notifier<ExportOptions> {
  late final _$args = ref.$arg as ExportSeed;
  ExportSeed get seed => _$args;

  ExportOptions build(ExportSeed seed);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ExportOptions, ExportOptions>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ExportOptions, ExportOptions>,
              ExportOptions,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
