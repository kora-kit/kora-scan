// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'archive_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ArchiveController)
final archiveControllerProvider = ArchiveControllerProvider._();

final class ArchiveControllerProvider
    extends $NotifierProvider<ArchiveController, ArchiveState> {
  ArchiveControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'archiveControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$archiveControllerHash();

  @$internal
  @override
  ArchiveController create() => ArchiveController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ArchiveState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ArchiveState>(value),
    );
  }
}

String _$archiveControllerHash() => r'de3a6231839e79ca12dc65ba5f7edfdd0be57455';

abstract class _$ArchiveController extends $Notifier<ArchiveState> {
  ArchiveState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ArchiveState, ArchiveState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ArchiveState, ArchiveState>,
              ArchiveState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
