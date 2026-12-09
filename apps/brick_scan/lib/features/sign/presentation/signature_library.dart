import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/sign/data/sign_providers.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'signature_library.g.dart';

@riverpod
class SignatureLibrary extends _$SignatureLibrary {
  @override
  Future<Result<List<SavedSignature>, SignFailure>> build() =>
      ref.watch(signRepositoryProvider).list();

  Future<Result<SavedSignature, SignFailure>> save(
    List<InkStroke> strokes, {
    InkStyle style = const InkStyle(),
  }) async {
    final saved = await ref
        .read(signRepositoryProvider)
        .save(strokes, style: style);
    if (saved is Ok && ref.mounted) ref.invalidateSelf();
    return saved;
  }

  Future<SignFailure?> delete(String id) async {
    final result = await ref.read(signRepositoryProvider).delete(id);
    ref.invalidateSelf();
    return switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
  }
}

@riverpod
Future<Result<Uint8List, SignFailure>> signatureInk(Ref ref, String id) =>
    ref.read(signRepositoryProvider).ink(id);

@riverpod
Future<Result<SignPage, SignFailure>> signPage(Ref ref, String pageId) =>
    ref.read(signRepositoryProvider).page(pageId);

@riverpod
Future<Result<TextStamp, SignFailure>> stampInk(Ref ref, String text) =>
    ref.read(signRepositoryProvider).stamp(text);
