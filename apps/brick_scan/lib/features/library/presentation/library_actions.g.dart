// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LibraryActions)
final libraryActionsProvider = LibraryActionsProvider._();

final class LibraryActionsProvider
    extends $NotifierProvider<LibraryActions, void> {
  LibraryActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryActionsHash();

  @$internal
  @override
  LibraryActions create() => LibraryActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$libraryActionsHash() => r'8c6c2627679ff18fc80e7453f5b8d2ce5bf9b24f';

abstract class _$LibraryActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
