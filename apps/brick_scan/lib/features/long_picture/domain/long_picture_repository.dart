import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/long_picture/domain/long_picture.dart';

abstract interface class LongPictureRepository {
  Future<int> newTicket();

  Future<void> cancel(int ticket);

  Future<Result<LongPicture, LongPictureFailure>> make({
    required int ticket,
    required String documentId,
    required LongPictureWidth width,
    required bool gap,
    required String folder,
    required String baseName,
    List<String>? pageIds,
  });
}
