// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_history.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EditHistory)
final editHistoryProvider = EditHistoryFamily._();

final class EditHistoryProvider
    extends $NotifierProvider<EditHistory, EditHistoryState> {
  EditHistoryProvider._({
    required EditHistoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'editHistoryProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$editHistoryHash();

  @override
  String toString() {
    return r'editHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  EditHistory create() => EditHistory();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EditHistoryState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EditHistoryState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EditHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$editHistoryHash() => r'adf12f84c59dd8d3a45860dc6ae84c22ed2e33a8';

final class EditHistoryFamily extends $Family
    with
        $ClassFamilyOverride<
          EditHistory,
          EditHistoryState,
          EditHistoryState,
          EditHistoryState,
          String
        > {
  EditHistoryFamily._()
    : super(
        retry: null,
        name: r'editHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  EditHistoryProvider call(String documentId) =>
      EditHistoryProvider._(argument: documentId, from: this);

  @override
  String toString() => r'editHistoryProvider';
}

abstract class _$EditHistory extends $Notifier<EditHistoryState> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  EditHistoryState build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EditHistoryState, EditHistoryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EditHistoryState, EditHistoryState>,
              EditHistoryState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
