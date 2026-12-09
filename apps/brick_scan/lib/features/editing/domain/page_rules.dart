import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';

enum ToolBlock { pdfPage, cardPage }

ToolBlock? scannedOnly(ScanPage page) =>
    page.fromPdf ? ToolBlock.pdfPage : null;

ToolBlock? plainScanOnly(ScanPage page) => page.fromPdf
    ? ToolBlock.pdfPage
    : page.card != null
    ? ToolBlock.cardPage
    : null;

const _inchRegions = {'US', 'LR', 'MM'};

bool usesInches(String? countryCode) => _inchRegions.contains(countryCode);

typedef PaperSize = ({double width, double height});

PaperSize paperMillimetres(PageSize size) => switch (size) {
  PageSize.a4 => (width: 210, height: 297),
  PageSize.letter => (width: 215.9, height: 279.4),
  PageSize.idCard => (width: 85.6, height: 53.98),
  PageSize.passport => (width: 125, height: 88),
};

String measure(double millimetres, {required bool inches}) {
  final value = inches ? millimetres / 25.4 : millimetres;
  final text = value.toStringAsFixed(inches ? 2 : 1);
  return text.contains('.')
      ? text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
      : text;
}
