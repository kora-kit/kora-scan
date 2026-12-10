// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'text_queue.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TextQueue)
final textQueueProvider = TextQueueProvider._();

final class TextQueueProvider extends $NotifierProvider<TextQueue, TextRun?> {
  TextQueueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textQueueProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textQueueHash();

  @$internal
  @override
  TextQueue create() => TextQueue();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextRun? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TextRun?>(value),
    );
  }
}

String _$textQueueHash() => r'a69f9ff7e53996a94606b06fb1988a4552c9e025';

abstract class _$TextQueue extends $Notifier<TextRun?> {
  TextRun? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TextRun?, TextRun?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TextRun?, TextRun?>,
              TextRun?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
