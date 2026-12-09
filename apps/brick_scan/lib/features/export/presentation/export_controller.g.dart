// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ExportController)
final exportControllerProvider = ExportControllerFamily._();

final class ExportControllerProvider
    extends $NotifierProvider<ExportController, ExportState> {
  ExportControllerProvider._({
    required ExportControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'exportControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$exportControllerHash();

  @override
  String toString() {
    return r'exportControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ExportController create() => ExportController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ExportControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$exportControllerHash() => r'505b3f6813755d2112e84e64f7b0d4c778178de5';

final class ExportControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ExportController,
          ExportState,
          ExportState,
          ExportState,
          String
        > {
  ExportControllerFamily._()
    : super(
        retry: null,
        name: r'exportControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ExportControllerProvider call(String documentId) =>
      ExportControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'exportControllerProvider';
}

abstract class _$ExportController extends $Notifier<ExportState> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  ExportState build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ExportState, ExportState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ExportState, ExportState>,
              ExportState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
