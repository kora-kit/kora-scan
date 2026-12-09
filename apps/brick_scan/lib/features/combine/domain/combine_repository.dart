import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/domain/combine_failure.dart';
import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';

typedef CombineProgress = ({int done, int total});

abstract interface class CombineRepository {
  Future<void> setUnlocked({required bool unlocked});

  Future<int> newTicket();

  Stream<CombineProgress> watch(int ticket);

  Future<void> cancel(int ticket);

  Future<Result<List<PageRange>, CombineFailure>> parseRanges(
    String text,
    int pageCount,
  );

  Future<Result<ScanDocument, CombineFailure>> merge({
    required int ticket,
    required List<String> documentIds,
    required String? folderId,
    required String title,
  });

  Future<Result<List<ScanDocument>, CombineFailure>> split({
    required int ticket,
    required String documentId,
    required List<SplitPart> parts,
  });
}
