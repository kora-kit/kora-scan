// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LibraryViewController)
final libraryViewControllerProvider = LibraryViewControllerProvider._();

final class LibraryViewControllerProvider
    extends $AsyncNotifierProvider<LibraryViewController, LibraryView> {
  LibraryViewControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryViewControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryViewControllerHash();

  @$internal
  @override
  LibraryViewController create() => LibraryViewController();
}

String _$libraryViewControllerHash() =>
    r'a2a1070a7b2bc3fa586a1b9406431df6818224bc';

abstract class _$LibraryViewController extends $AsyncNotifier<LibraryView> {
  FutureOr<LibraryView> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<LibraryView>, LibraryView>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<LibraryView>, LibraryView>,
              AsyncValue<LibraryView>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(libraryDocuments)
final libraryDocumentsProvider = LibraryDocumentsFamily._();

final class LibraryDocumentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<LibraryDocuments>,
          LibraryDocuments,
          FutureOr<LibraryDocuments>
        >
    with $FutureModifier<LibraryDocuments>, $FutureProvider<LibraryDocuments> {
  LibraryDocumentsProvider._({
    required LibraryDocumentsFamily super.from,
    required LibraryScope super.argument,
  }) : super(
         retry: null,
         name: r'libraryDocumentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryDocumentsHash();

  @override
  String toString() {
    return r'libraryDocumentsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<LibraryDocuments> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LibraryDocuments> create(Ref ref) {
    final argument = this.argument as LibraryScope;
    return libraryDocuments(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryDocumentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryDocumentsHash() => r'91ba4f223c14dbc6223783ebb524b9575f583988';

final class LibraryDocumentsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<LibraryDocuments>, LibraryScope> {
  LibraryDocumentsFamily._()
    : super(
        retry: null,
        name: r'libraryDocumentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LibraryDocumentsProvider call(LibraryScope scope) =>
      LibraryDocumentsProvider._(argument: scope, from: this);

  @override
  String toString() => r'libraryDocumentsProvider';
}

@ProviderFor(libraryEntries)
final libraryEntriesProvider = LibraryEntriesFamily._();

final class LibraryEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<List<LibraryEntry>, DocumentFailure>>,
          Result<List<LibraryEntry>, DocumentFailure>,
          FutureOr<Result<List<LibraryEntry>, DocumentFailure>>
        >
    with
        $FutureModifier<Result<List<LibraryEntry>, DocumentFailure>>,
        $FutureProvider<Result<List<LibraryEntry>, DocumentFailure>> {
  LibraryEntriesProvider._({
    required LibraryEntriesFamily super.from,
    required LibraryScope super.argument,
  }) : super(
         retry: null,
         name: r'libraryEntriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryEntriesHash();

  @override
  String toString() {
    return r'libraryEntriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<List<LibraryEntry>, DocumentFailure>>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<List<LibraryEntry>, DocumentFailure>> create(Ref ref) {
    final argument = this.argument as LibraryScope;
    return libraryEntries(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryEntriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryEntriesHash() => r'd4babe64f1146028c7761f6bfee94a094331c1a5';

final class LibraryEntriesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<List<LibraryEntry>, DocumentFailure>>,
          LibraryScope
        > {
  LibraryEntriesFamily._()
    : super(
        retry: null,
        name: r'libraryEntriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LibraryEntriesProvider call(LibraryScope scope) =>
      LibraryEntriesProvider._(argument: scope, from: this);

  @override
  String toString() => r'libraryEntriesProvider';
}

@ProviderFor(folderTree)
final folderTreeProvider = FolderTreeProvider._();

final class FolderTreeProvider
    extends $FunctionalProvider<FolderTree, FolderTree, FolderTree>
    with $Provider<FolderTree> {
  FolderTreeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'folderTreeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$folderTreeHash();

  @$internal
  @override
  $ProviderElement<FolderTree> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FolderTree create(Ref ref) {
    return folderTree(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FolderTree value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FolderTree>(value),
    );
  }
}

String _$folderTreeHash() => r'30bf87b9f4043bd30e5f95bd48561da48abb0a2b';

@ProviderFor(folderCounts)
final folderCountsProvider = FolderCountsProvider._();

final class FolderCountsProvider
    extends
        $FunctionalProvider<
          Map<String?, int>,
          Map<String?, int>,
          Map<String?, int>
        >
    with $Provider<Map<String?, int>> {
  FolderCountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'folderCountsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$folderCountsHash();

  @$internal
  @override
  $ProviderElement<Map<String?, int>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String?, int> create(Ref ref) {
    return folderCounts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String?, int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String?, int>>(value),
    );
  }
}

String _$folderCountsHash() => r'347ddd79eb68acf785e2ac51e532d9b7395dce78';

@ProviderFor(libraryThumbnail)
final libraryThumbnailProvider = LibraryThumbnailFamily._();

final class LibraryThumbnailProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<Uint8List, LibraryFailure>>,
          Result<Uint8List, LibraryFailure>,
          FutureOr<Result<Uint8List, LibraryFailure>>
        >
    with
        $FutureModifier<Result<Uint8List, LibraryFailure>>,
        $FutureProvider<Result<Uint8List, LibraryFailure>> {
  LibraryThumbnailProvider._({
    required LibraryThumbnailFamily super.from,
    required (String, DateTime) super.argument,
  }) : super(
         retry: null,
         name: r'libraryThumbnailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryThumbnailHash();

  @override
  String toString() {
    return r'libraryThumbnailProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Result<Uint8List, LibraryFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<Uint8List, LibraryFailure>> create(Ref ref) {
    final argument = this.argument as (String, DateTime);
    return libraryThumbnail(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryThumbnailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryThumbnailHash() => r'23c76be17cdc980c0f0f5fb4de3f52c8fed69122';

final class LibraryThumbnailFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<Uint8List, LibraryFailure>>,
          (String, DateTime)
        > {
  LibraryThumbnailFamily._()
    : super(
        retry: null,
        name: r'libraryThumbnailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LibraryThumbnailProvider call(String documentId, DateTime changedAt) =>
      LibraryThumbnailProvider._(argument: (documentId, changedAt), from: this);

  @override
  String toString() => r'libraryThumbnailProvider';
}

@ProviderFor(LibrarySelection)
final librarySelectionProvider = LibrarySelectionProvider._();

final class LibrarySelectionProvider
    extends $NotifierProvider<LibrarySelection, Set<String>?> {
  LibrarySelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'librarySelectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$librarySelectionHash();

  @$internal
  @override
  LibrarySelection create() => LibrarySelection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>?>(value),
    );
  }
}

String _$librarySelectionHash() => r'664bc6e47dbe04fad653af0803dc042a166dd562';

abstract class _$LibrarySelection extends $Notifier<Set<String>?> {
  Set<String>? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>?, Set<String>?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>?, Set<String>?>,
              Set<String>?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(LibraryWelcome)
final libraryWelcomeProvider = LibraryWelcomeProvider._();

final class LibraryWelcomeProvider
    extends $AsyncNotifierProvider<LibraryWelcome, bool> {
  LibraryWelcomeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryWelcomeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryWelcomeHash();

  @$internal
  @override
  LibraryWelcome create() => LibraryWelcome();
}

String _$libraryWelcomeHash() => r'4fd25285094265fcb8404dd4d1d988115372e10b';

abstract class _$LibraryWelcome extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ReadAutomatically)
final readAutomaticallyProvider = ReadAutomaticallyProvider._();

final class ReadAutomaticallyProvider
    extends $AsyncNotifierProvider<ReadAutomatically, bool> {
  ReadAutomaticallyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readAutomaticallyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readAutomaticallyHash();

  @$internal
  @override
  ReadAutomatically create() => ReadAutomatically();
}

String _$readAutomaticallyHash() => r'06cb50108fc4f7ea40fd74f562641786d40fce23';

abstract class _$ReadAutomatically extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(LibraryScopeChoice)
final libraryScopeChoiceProvider = LibraryScopeChoiceProvider._();

final class LibraryScopeChoiceProvider
    extends $NotifierProvider<LibraryScopeChoice, LibraryScope> {
  LibraryScopeChoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryScopeChoiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryScopeChoiceHash();

  @$internal
  @override
  LibraryScopeChoice create() => LibraryScopeChoice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryScope value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryScope>(value),
    );
  }
}

String _$libraryScopeChoiceHash() =>
    r'ae5a869aacca2420b960ca771314da4266f9415b';

abstract class _$LibraryScopeChoice extends $Notifier<LibraryScope> {
  LibraryScope build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LibraryScope, LibraryScope>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LibraryScope, LibraryScope>,
              LibraryScope,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
