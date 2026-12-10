// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_scan.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SaveScan)
final saveScanProvider = SaveScanFamily._();

final class SaveScanProvider
    extends $NotifierProvider<SaveScan, SaveScanState> {
  SaveScanProvider._({
    required SaveScanFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'saveScanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$saveScanHash();

  @override
  String toString() {
    return r'saveScanProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SaveScan create() => SaveScan();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveScanState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveScanState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SaveScanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$saveScanHash() => r'bf477fa55aa6d1e17b9f6ffde53dad86166ed66b';

final class SaveScanFamily extends $Family
    with
        $ClassFamilyOverride<
          SaveScan,
          SaveScanState,
          SaveScanState,
          SaveScanState,
          String
        > {
  SaveScanFamily._()
    : super(
        retry: null,
        name: r'saveScanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SaveScanProvider call(String documentIds) =>
      SaveScanProvider._(argument: documentIds, from: this);

  @override
  String toString() => r'saveScanProvider';
}

abstract class _$SaveScan extends $Notifier<SaveScanState> {
  late final _$args = ref.$arg as String;
  String get documentIds => _$args;

  SaveScanState build(String documentIds);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SaveScanState, SaveScanState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SaveScanState, SaveScanState>,
              SaveScanState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
