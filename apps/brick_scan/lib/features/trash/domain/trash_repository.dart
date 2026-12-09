import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/features/trash/domain/trash_failure.dart';

abstract interface class TrashRepository {
  Future<Result<List<DeletedScan>, TrashFailure>> list();

  Future<Result<RestoredScan, TrashFailure>> restore(String id);

  Future<Result<int, TrashFailure>> remove(String id);

  Future<Result<int, TrashFailure>> empty();
}
