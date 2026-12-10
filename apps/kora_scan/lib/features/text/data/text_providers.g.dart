// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'text_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(textRepository)
final textRepositoryProvider = TextRepositoryProvider._();

final class TextRepositoryProvider
    extends $FunctionalProvider<TextRepository, TextRepository, TextRepository>
    with $Provider<TextRepository> {
  TextRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textRepositoryHash();

  @$internal
  @override
  $ProviderElement<TextRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TextRepository create(Ref ref) {
    return textRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TextRepository>(value),
    );
  }
}

String _$textRepositoryHash() => r'2a21e251baa40e8117dc1f73d1b92b5f7f493928';
