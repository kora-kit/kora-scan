// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'incoming_import.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(IncomingImport)
final incomingImportProvider = IncomingImportProvider._();

final class IncomingImportProvider
    extends $NotifierProvider<IncomingImport, IncomingResult?> {
  IncomingImportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomingImportProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomingImportHash();

  @$internal
  @override
  IncomingImport create() => IncomingImport();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IncomingResult? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IncomingResult?>(value),
    );
  }
}

String _$incomingImportHash() => r'3bb2cb878892ba394fd87c42edbb6ec7b05a9f9f';

abstract class _$IncomingImport extends $Notifier<IncomingResult?> {
  IncomingResult? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<IncomingResult?, IncomingResult?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<IncomingResult?, IncomingResult?>,
              IncomingResult?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
