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
          AsyncValue<({DateTime? date, List<String> headings})>,
          ({DateTime? date, List<String> headings}),
          FutureOr<({DateTime? date, List<String> headings})>
        >
    with
        $FutureModifier<({DateTime? date, List<String> headings})>,
        $FutureProvider<({DateTime? date, List<String> headings})> {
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
  $FutureProviderElement<({DateTime? date, List<String> headings})>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<({DateTime? date, List<String> headings})> create(Ref ref) {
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

String _$titleIdeasHash() => r'a86769d8a970048ee44a8bb2ca8ad5ffa633adf7';

final class TitleIdeasFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<({DateTime? date, List<String> headings})>,
          String
        > {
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
