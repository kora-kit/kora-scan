// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'text_status_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(textStatus)
final textStatusProvider = TextStatusFamily._();

final class TextStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<TextStatus, TextFailure>>,
          Result<TextStatus, TextFailure>,
          FutureOr<Result<TextStatus, TextFailure>>
        >
    with
        $FutureModifier<Result<TextStatus, TextFailure>>,
        $FutureProvider<Result<TextStatus, TextFailure>> {
  TextStatusProvider._({
    required TextStatusFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'textStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$textStatusHash();

  @override
  String toString() {
    return r'textStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<TextStatus, TextFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<TextStatus, TextFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return textStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TextStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$textStatusHash() => r'8902d616013ab47de2939dc3926db6febd691111';

final class TextStatusFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<TextStatus, TextFailure>>,
          String
        > {
  TextStatusFamily._()
    : super(
        retry: null,
        name: r'textStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TextStatusProvider call(String documentId) =>
      TextStatusProvider._(argument: documentId, from: this);

  @override
  String toString() => r'textStatusProvider';
}
