import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';

enum CardLayout { oneSheet, sidePerPage }

bool _isSheet(ScanPage page) => page.card?.back != null;

bool _isSide(ScanPage page) =>
    page.card == null && !page.fromPdf && page.pageSize == PageSize.idCard;

CardLayout? cardLayoutOf(List<ScanPage> pages) {
  if (pages.any(_isSheet)) return CardLayout.oneSheet;
  for (var index = 0; index + 1 < pages.length; index++) {
    if (_isSide(pages[index]) && _isSide(pages[index + 1])) {
      return CardLayout.sidePerPage;
    }
  }
  return null;
}
