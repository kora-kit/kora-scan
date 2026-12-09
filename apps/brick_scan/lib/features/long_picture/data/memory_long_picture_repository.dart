import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/long_picture/domain/long_picture.dart';
import 'package:brick_scan/features/long_picture/domain/long_picture_repository.dart';

typedef LongPictureAsk = ({
  String documentId,
  LongPictureWidth width,
  bool gap,
  List<String>? pageIds,
});

class MemoryLongPictureRepository implements LongPictureRepository {
  new({this.pageHeight = 1500, this.maxHeight = 16384});

  final int pageHeight;
  final int maxHeight;
  LongPictureFailure? failure;
  final asked = <LongPictureAsk>[];
  final cancelled = <int>{};
  int pages = 1;
  int _tickets = 0;

  @override
  Future<int> newTicket() async => ++_tickets;

  @override
  Future<void> cancel(int ticket) async => cancelled.add(ticket);

  @override
  Future<Result<LongPicture, LongPictureFailure>> make({
    required int ticket,
    required String documentId,
    required LongPictureWidth width,
    required bool gap,
    required String folder,
    required String baseName,
    List<String>? pageIds,
  }) async {
    asked.add((
      documentId: documentId,
      width: width,
      gap: gap,
      pageIds: pageIds,
    ));
    if (cancelled.contains(ticket)) return const Err(LongPictureCancelled());
    final refused = failure;
    if (refused != null) return Err(refused);
    final count = pageIds?.length ?? pages;
    final scaled =
        pageHeight * width.pixels ~/ LongPictureWidth.standard.pixels;
    final height = count * scaled;
    if (height > maxHeight) return const Err(LongPictureTooTall());
    return Ok((
      path: '$folder/$baseName.jpg',
      width: width.pixels,
      height: height,
      pageCount: count,
    ));
  }
}
