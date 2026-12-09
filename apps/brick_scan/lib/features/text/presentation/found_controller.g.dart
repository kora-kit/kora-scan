// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'found_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(foundMatches)
final foundMatchesProvider = FoundMatchesFamily._();

final class FoundMatchesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<List<FoundMatch>, TextFailure>>,
          Result<List<FoundMatch>, TextFailure>,
          FutureOr<Result<List<FoundMatch>, TextFailure>>
        >
    with
        $FutureModifier<Result<List<FoundMatch>, TextFailure>>,
        $FutureProvider<Result<List<FoundMatch>, TextFailure>> {
  FoundMatchesProvider._({
    required FoundMatchesFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'foundMatchesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$foundMatchesHash();

  @override
  String toString() {
    return r'foundMatchesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Result<List<FoundMatch>, TextFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<List<FoundMatch>, TextFailure>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return foundMatches(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is FoundMatchesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$foundMatchesHash() => r'3bd3e2093c3450b7ac77d1b7ac7e0ff0ae46cd47';

final class FoundMatchesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<List<FoundMatch>, TextFailure>>,
          (String, String)
        > {
  FoundMatchesFamily._()
    : super(
        retry: null,
        name: r'foundMatchesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FoundMatchesProvider call(String documentId, String query) =>
      FoundMatchesProvider._(argument: (documentId, query), from: this);

  @override
  String toString() => r'foundMatchesProvider';
}
