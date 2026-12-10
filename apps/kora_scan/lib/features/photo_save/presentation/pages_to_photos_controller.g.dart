// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pages_to_photos_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PagesToPhotosController)
final pagesToPhotosControllerProvider = PagesToPhotosControllerFamily._();

final class PagesToPhotosControllerProvider
    extends $NotifierProvider<PagesToPhotosController, PagesToPhotosState> {
  PagesToPhotosControllerProvider._({
    required PagesToPhotosControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'pagesToPhotosControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pagesToPhotosControllerHash();

  @override
  String toString() {
    return r'pagesToPhotosControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PagesToPhotosController create() => PagesToPhotosController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PagesToPhotosState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PagesToPhotosState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PagesToPhotosControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pagesToPhotosControllerHash() =>
    r'b92cb31fbf81df95e90b97bb1a9ee7e338e33152';

final class PagesToPhotosControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          PagesToPhotosController,
          PagesToPhotosState,
          PagesToPhotosState,
          PagesToPhotosState,
          String
        > {
  PagesToPhotosControllerFamily._()
    : super(
        retry: null,
        name: r'pagesToPhotosControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PagesToPhotosControllerProvider call(String documentId) =>
      PagesToPhotosControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'pagesToPhotosControllerProvider';
}

abstract class _$PagesToPhotosController extends $Notifier<PagesToPhotosState> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  PagesToPhotosState build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PagesToPhotosState, PagesToPhotosState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PagesToPhotosState, PagesToPhotosState>,
              PagesToPhotosState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
