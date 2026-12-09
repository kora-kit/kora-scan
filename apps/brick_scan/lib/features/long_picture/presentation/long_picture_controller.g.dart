// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'long_picture_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LongPictureController)
final longPictureControllerProvider = LongPictureControllerFamily._();

final class LongPictureControllerProvider
    extends $NotifierProvider<LongPictureController, LongPictureState> {
  LongPictureControllerProvider._({
    required LongPictureControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'longPictureControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$longPictureControllerHash();

  @override
  String toString() {
    return r'longPictureControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LongPictureController create() => LongPictureController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LongPictureState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LongPictureState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LongPictureControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$longPictureControllerHash() =>
    r'25daeca7dce36f2ad6e0361ea45348961a890dcb';

final class LongPictureControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          LongPictureController,
          LongPictureState,
          LongPictureState,
          LongPictureState,
          String
        > {
  LongPictureControllerFamily._()
    : super(
        retry: null,
        name: r'longPictureControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LongPictureControllerProvider call(String documentId) =>
      LongPictureControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'longPictureControllerProvider';
}

abstract class _$LongPictureController extends $Notifier<LongPictureState> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  LongPictureState build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LongPictureState, LongPictureState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LongPictureState, LongPictureState>,
              LongPictureState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
