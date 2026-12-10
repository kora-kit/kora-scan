// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_thumb.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(toolPageImage)
final toolPageImageProvider = ToolPageImageFamily._();

final class ToolPageImageProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List?>,
          Uint8List?,
          FutureOr<Uint8List?>
        >
    with $FutureModifier<Uint8List?>, $FutureProvider<Uint8List?> {
  ToolPageImageProvider._({
    required ToolPageImageFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: null,
         name: r'toolPageImageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$toolPageImageHash();

  @override
  String toString() {
    return r'toolPageImageProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List?> create(Ref ref) {
    final argument = this.argument as (String, int);
    return toolPageImage(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ToolPageImageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$toolPageImageHash() => r'6e6f15af143db80cbfcdbaa8ad1350bfdcc9aaf7';

final class ToolPageImageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List?>, (String, int)> {
  ToolPageImageFamily._()
    : super(
        retry: null,
        name: r'toolPageImageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ToolPageImageProvider call(String pageId, int side) =>
      ToolPageImageProvider._(argument: (pageId, side), from: this);

  @override
  String toString() => r'toolPageImageProvider';
}
