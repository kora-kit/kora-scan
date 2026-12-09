// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fresh_scan.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FreshScan)
final freshScanProvider = FreshScanFamily._();

final class FreshScanProvider extends $NotifierProvider<FreshScan, bool> {
  FreshScanProvider._({
    required FreshScanFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'freshScanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$freshScanHash();

  @override
  String toString() {
    return r'freshScanProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FreshScan create() => FreshScan();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FreshScanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$freshScanHash() => r'0a3842a83a3984c391d039d568481afdf34d1264';

final class FreshScanFamily extends $Family
    with $ClassFamilyOverride<FreshScan, bool, bool, bool, String> {
  FreshScanFamily._()
    : super(
        retry: null,
        name: r'freshScanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FreshScanProvider call(String documentId) =>
      FreshScanProvider._(argument: documentId, from: this);

  @override
  String toString() => r'freshScanProvider';
}

abstract class _$FreshScan extends $Notifier<bool> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  bool build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
