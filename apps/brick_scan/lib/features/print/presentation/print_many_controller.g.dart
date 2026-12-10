// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'print_many_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PrintManyController)
final printManyControllerProvider = PrintManyControllerProvider._();

final class PrintManyControllerProvider
    extends $NotifierProvider<PrintManyController, PrintManyState> {
  PrintManyControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'printManyControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$printManyControllerHash();

  @$internal
  @override
  PrintManyController create() => PrintManyController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrintManyState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrintManyState>(value),
    );
  }
}

String _$printManyControllerHash() =>
    r'8da815fd2cf664e13b9c2a0c4fed352ffe8ef2ef';

abstract class _$PrintManyController extends $Notifier<PrintManyState> {
  PrintManyState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PrintManyState, PrintManyState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PrintManyState, PrintManyState>,
              PrintManyState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
