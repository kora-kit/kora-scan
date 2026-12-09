import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/flatten/domain/flatten_failure.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';

typedef FlattenProgress = ({int done, int total});

typedef FlattenReport = ({
  List<String> flattened,
  List<String> refused,
  bool cancelled,
});

abstract interface class FlattenRepository {
  Future<int> newTicket();

  Stream<FlattenProgress> watch(int ticket);

  Future<void> cancel(int ticket);

  Future<Result<SignPage, FlattenFailure>> current(String pageId);

  Future<Result<SignPage, FlattenFailure>> preview(String pageId);

  Future<Result<void, FlattenFailure>> setPage(
    String pageId, {
    required bool on,
  });

  Future<Result<FlattenReport, FlattenFailure>> setDocument({
    required int ticket,
    required String documentId,
    required bool on,
  });
}
