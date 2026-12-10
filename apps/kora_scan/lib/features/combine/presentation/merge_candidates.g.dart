// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'merge_candidates.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(mergeCandidates)
final mergeCandidatesProvider = MergeCandidatesProvider._();

final class MergeCandidatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<List<MergeGroup>, CombineFailure>>,
          Result<List<MergeGroup>, CombineFailure>,
          FutureOr<Result<List<MergeGroup>, CombineFailure>>
        >
    with
        $FutureModifier<Result<List<MergeGroup>, CombineFailure>>,
        $FutureProvider<Result<List<MergeGroup>, CombineFailure>> {
  MergeCandidatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mergeCandidatesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mergeCandidatesHash();

  @$internal
  @override
  $FutureProviderElement<Result<List<MergeGroup>, CombineFailure>>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<List<MergeGroup>, CombineFailure>> create(Ref ref) {
    return mergeCandidates(ref);
  }
}

String _$mergeCandidatesHash() => r'564e6c3ac8f78cca022b839b3ddfd1384a216e21';

@ProviderFor(mergeMatches)
final mergeMatchesProvider = MergeMatchesFamily._();

final class MergeMatchesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>?>,
          Set<String>?,
          FutureOr<Set<String>?>
        >
    with $FutureModifier<Set<String>?>, $FutureProvider<Set<String>?> {
  MergeMatchesProvider._({
    required MergeMatchesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'mergeMatchesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mergeMatchesHash();

  @override
  String toString() {
    return r'mergeMatchesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Set<String>?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>?> create(Ref ref) {
    final argument = this.argument as String;
    return mergeMatches(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MergeMatchesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mergeMatchesHash() => r'3317a49c1fcfb15a368e8f658e6095ded8d6368b';

final class MergeMatchesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Set<String>?>, String> {
  MergeMatchesFamily._()
    : super(
        retry: null,
        name: r'mergeMatchesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MergeMatchesProvider call(String query) =>
      MergeMatchesProvider._(argument: query, from: this);

  @override
  String toString() => r'mergeMatchesProvider';
}

@ProviderFor(mergeFolders)
final mergeFoldersProvider = MergeFoldersProvider._();

final class MergeFoldersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ScanFolder>>,
          List<ScanFolder>,
          FutureOr<List<ScanFolder>>
        >
    with $FutureModifier<List<ScanFolder>>, $FutureProvider<List<ScanFolder>> {
  MergeFoldersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mergeFoldersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mergeFoldersHash();

  @$internal
  @override
  $FutureProviderElement<List<ScanFolder>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ScanFolder>> create(Ref ref) {
    return mergeFolders(ref);
  }
}

String _$mergeFoldersHash() => r'd7e35629b13a715495aa715f703ce1e0a1fe95db';
