// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_look.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SessionLook)
final sessionLookProvider = SessionLookProvider._();

final class SessionLookProvider
    extends $NotifierProvider<SessionLook, PageLook?> {
  SessionLookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionLookProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionLookHash();

  @$internal
  @override
  SessionLook create() => SessionLook();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PageLook? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PageLook?>(value),
    );
  }
}

String _$sessionLookHash() => r'4e9afec3b78fd117c28e77d14916643cc15b2022';

abstract class _$SessionLook extends $Notifier<PageLook?> {
  PageLook? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PageLook?, PageLook?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PageLook?, PageLook?>,
              PageLook?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
