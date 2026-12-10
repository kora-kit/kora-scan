// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ContactController)
final contactControllerProvider = ContactControllerFamily._();

final class ContactControllerProvider
    extends
        $AsyncNotifierProvider<
          ContactController,
          Result<ContactCard, TextFailure>
        > {
  ContactControllerProvider._({
    required ContactControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'contactControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$contactControllerHash();

  @override
  String toString() {
    return r'contactControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ContactController create() => ContactController();

  @override
  bool operator ==(Object other) {
    return other is ContactControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$contactControllerHash() => r'25424105afb7f5eef29e71649aabae8b5922aaab';

final class ContactControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ContactController,
          AsyncValue<Result<ContactCard, TextFailure>>,
          Result<ContactCard, TextFailure>,
          FutureOr<Result<ContactCard, TextFailure>>,
          String
        > {
  ContactControllerFamily._()
    : super(
        retry: null,
        name: r'contactControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ContactControllerProvider call(String documentId) =>
      ContactControllerProvider._(argument: documentId, from: this);

  @override
  String toString() => r'contactControllerProvider';
}

abstract class _$ContactController
    extends $AsyncNotifier<Result<ContactCard, TextFailure>> {
  late final _$args = ref.$arg as String;
  String get documentId => _$args;

  FutureOr<Result<ContactCard, TextFailure>> build(String documentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<ContactCard, TextFailure>>,
              Result<ContactCard, TextFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<ContactCard, TextFailure>>,
                Result<ContactCard, TextFailure>
              >,
              AsyncValue<Result<ContactCard, TextFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
