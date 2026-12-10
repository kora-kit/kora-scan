// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'incoming_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(incomingFiles)
final incomingFilesProvider = IncomingFilesProvider._();

final class IncomingFilesProvider
    extends $FunctionalProvider<IncomingFiles, IncomingFiles, IncomingFiles>
    with $Provider<IncomingFiles> {
  IncomingFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomingFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomingFilesHash();

  @$internal
  @override
  $ProviderElement<IncomingFiles> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IncomingFiles create(Ref ref) {
    return incomingFiles(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IncomingFiles value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IncomingFiles>(value),
    );
  }
}

String _$incomingFilesHash() => r'b00e3750916244626ddbc8e07ab85173d1a2e965';
