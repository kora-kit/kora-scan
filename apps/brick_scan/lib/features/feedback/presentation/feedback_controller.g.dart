// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FeedbackController)
final feedbackControllerProvider = FeedbackControllerProvider._();

final class FeedbackControllerProvider
    extends $NotifierProvider<FeedbackController, FeedbackState> {
  FeedbackControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedbackControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedbackControllerHash();

  @$internal
  @override
  FeedbackController create() => FeedbackController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedbackState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedbackState>(value),
    );
  }
}

String _$feedbackControllerHash() =>
    r'ca0a9d8d78dc174485813d51a97eae1bdae1911a';

abstract class _$FeedbackController extends $Notifier<FeedbackState> {
  FeedbackState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FeedbackState, FeedbackState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FeedbackState, FeedbackState>,
              FeedbackState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
