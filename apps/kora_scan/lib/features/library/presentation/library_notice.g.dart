// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_notice.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LibraryNoticeBoard)
final libraryNoticeBoardProvider = LibraryNoticeBoardProvider._();

final class LibraryNoticeBoardProvider
    extends $NotifierProvider<LibraryNoticeBoard, LibraryNotice?> {
  LibraryNoticeBoardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryNoticeBoardProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryNoticeBoardHash();

  @$internal
  @override
  LibraryNoticeBoard create() => LibraryNoticeBoard();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryNotice? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryNotice?>(value),
    );
  }
}

String _$libraryNoticeBoardHash() =>
    r'6304a33641fddc6fcb0eaa0823825ff9a6c21546';

abstract class _$LibraryNoticeBoard extends $Notifier<LibraryNotice?> {
  LibraryNotice? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LibraryNotice?, LibraryNotice?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LibraryNotice?, LibraryNotice?>,
              LibraryNotice?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
