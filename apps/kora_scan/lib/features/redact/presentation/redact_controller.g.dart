// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'redact_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RedactController)
final redactControllerProvider = RedactControllerFamily._();

final class RedactControllerProvider
    extends $NotifierProvider<RedactController, RedactState> {
  RedactControllerProvider._({
    required RedactControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'redactControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$redactControllerHash();

  @override
  String toString() {
    return r'redactControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RedactController create() => RedactController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RedactState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RedactState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RedactControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$redactControllerHash() => r'0dbca934237947013336508dab4c6f25692edca7';

final class RedactControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          RedactController,
          RedactState,
          RedactState,
          RedactState,
          String
        > {
  RedactControllerFamily._()
    : super(
        retry: null,
        name: r'redactControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RedactControllerProvider call(String documentId) =>
      RedactControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'redactControllerProvider';
}

abstract class _$RedactController extends $Notifier<RedactState> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  RedactState build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RedactState, RedactState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RedactState, RedactState>,
              RedactState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
