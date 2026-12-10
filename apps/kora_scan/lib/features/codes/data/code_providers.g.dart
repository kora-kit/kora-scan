// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'code_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(codeActions)
final codeActionsProvider = CodeActionsProvider._();

final class CodeActionsProvider
    extends $FunctionalProvider<CodeActions, CodeActions, CodeActions>
    with $Provider<CodeActions> {
  CodeActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'codeActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$codeActionsHash();

  @$internal
  @override
  $ProviderElement<CodeActions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CodeActions create(Ref ref) {
    return codeActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CodeActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CodeActions>(value),
    );
  }
}

String _$codeActionsHash() => r'3b081065590f980e5a3734a62627a08d2c06d9a0';
