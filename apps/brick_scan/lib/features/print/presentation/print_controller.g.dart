// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'print_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PrintController)
final printControllerProvider = PrintControllerFamily._();

final class PrintControllerProvider
    extends $NotifierProvider<PrintController, PrintState> {
  PrintControllerProvider._({
    required PrintControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'printControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$printControllerHash();

  @override
  String toString() {
    return r'printControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PrintController create() => PrintController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrintState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrintState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PrintControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$printControllerHash() => r'b37a4df5e9e5811d96f7b5fdb030f51fe7cf63e3';

final class PrintControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          PrintController,
          PrintState,
          PrintState,
          PrintState,
          String
        > {
  PrintControllerFamily._()
    : super(
        retry: null,
        name: r'printControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PrintControllerProvider call(String documentId) =>
      PrintControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'printControllerProvider';
}

abstract class _$PrintController extends $Notifier<PrintState> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  PrintState build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PrintState, PrintState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PrintState, PrintState>,
              PrintState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
