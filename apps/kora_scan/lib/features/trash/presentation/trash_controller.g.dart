// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trash_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TrashController)
final trashControllerProvider = TrashControllerProvider._();

final class TrashControllerProvider
    extends
        $AsyncNotifierProvider<
          TrashController,
          Result<List<DeletedScan>, TrashFailure>
        > {
  TrashControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trashControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trashControllerHash();

  @$internal
  @override
  TrashController create() => TrashController();
}

String _$trashControllerHash() => r'ee191363b0d288e9ae5a3b2bbe6e76a78875101a';

abstract class _$TrashController
    extends $AsyncNotifier<Result<List<DeletedScan>, TrashFailure>> {
  FutureOr<Result<List<DeletedScan>, TrashFailure>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<List<DeletedScan>, TrashFailure>>,
              Result<List<DeletedScan>, TrashFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<List<DeletedScan>, TrashFailure>>,
                Result<List<DeletedScan>, TrashFailure>
              >,
              AsyncValue<Result<List<DeletedScan>, TrashFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
