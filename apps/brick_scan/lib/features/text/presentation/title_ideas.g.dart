// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_ideas.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(titleIdeas)
final titleIdeasProvider = TitleIdeasFamily._();

final class TitleIdeasProvider
    extends
        $FunctionalProvider<
          AsyncValue<TitleIdeas>,
          TitleIdeas,
          FutureOr<TitleIdeas>
        >
    with $FutureModifier<TitleIdeas>, $FutureProvider<TitleIdeas> {
  TitleIdeasProvider._({
    required TitleIdeasFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'titleIdeasProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleIdeasHash();

  @override
  String toString() {
    return r'titleIdeasProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<TitleIdeas> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<TitleIdeas> create(Ref ref) {
    final argument = this.argument as String;
    return titleIdeas(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleIdeasProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleIdeasHash() => r'638051ac04ff97557f5e4f1b806cfa42b6bbdf07';

final class TitleIdeasFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<TitleIdeas>, String> {
  TitleIdeasFamily._()
    : super(
        retry: null,
        name: r'titleIdeasProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TitleIdeasProvider call(String documentId) =>
      TitleIdeasProvider._(argument: documentId, from: this);

  @override
  String toString() => r'titleIdeasProvider';
}
