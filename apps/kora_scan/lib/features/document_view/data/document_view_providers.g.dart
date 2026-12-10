// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_view_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(documentViewRepository)
final documentViewRepositoryProvider = DocumentViewRepositoryProvider._();

final class DocumentViewRepositoryProvider
    extends
        $FunctionalProvider<
          DocumentViewRepository,
          DocumentViewRepository,
          DocumentViewRepository
        >
    with $Provider<DocumentViewRepository> {
  DocumentViewRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'documentViewRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$documentViewRepositoryHash();

  @$internal
  @override
  $ProviderElement<DocumentViewRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DocumentViewRepository create(Ref ref) {
    return documentViewRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DocumentViewRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DocumentViewRepository>(value),
    );
  }
}

String _$documentViewRepositoryHash() =>
    r'71c26f56aea2280122471c1a3604bf73524c6a8c';

@ProviderFor(textOutlet)
final textOutletProvider = TextOutletProvider._();

final class TextOutletProvider
    extends $FunctionalProvider<TextOutlet, TextOutlet, TextOutlet>
    with $Provider<TextOutlet> {
  TextOutletProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textOutletProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textOutletHash();

  @$internal
  @override
  $ProviderElement<TextOutlet> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TextOutlet create(Ref ref) {
    return textOutlet(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextOutlet value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TextOutlet>(value),
    );
  }
}

String _$textOutletHash() => r'7a95703964bde8e53f5968b7ffe04c54930d4596';

@ProviderFor(viewPreferences)
final viewPreferencesProvider = ViewPreferencesProvider._();

final class ViewPreferencesProvider
    extends
        $FunctionalProvider<ViewPreferences, ViewPreferences, ViewPreferences>
    with $Provider<ViewPreferences> {
  ViewPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'viewPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$viewPreferencesHash();

  @$internal
  @override
  $ProviderElement<ViewPreferences> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ViewPreferences create(Ref ref) {
    return viewPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ViewPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ViewPreferences>(value),
    );
  }
}

String _$viewPreferencesHash() => r'43c4c44e01a2348e4ce96a1b24a7566049b0bbf2';
