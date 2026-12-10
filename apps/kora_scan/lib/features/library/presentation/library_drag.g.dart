// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_drag.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LibraryDrag)
final libraryDragProvider = LibraryDragProvider._();

final class LibraryDragProvider
    extends $NotifierProvider<LibraryDrag, LibraryDragState?> {
  LibraryDragProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryDragProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryDragHash();

  @$internal
  @override
  LibraryDrag create() => LibraryDrag();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryDragState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryDragState?>(value),
    );
  }
}

String _$libraryDragHash() => r'68f697027a7c63e08bc64a8c776132bfdf3c953a';

abstract class _$LibraryDrag extends $Notifier<LibraryDragState?> {
  LibraryDragState? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LibraryDragState?, LibraryDragState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LibraryDragState?, LibraryDragState?>,
              LibraryDragState?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
