import 'package:brick_scan/features/documents/domain/scan_document.dart';

typedef MarkedRange = ({int start, int length});

typedef FoundLine = ({
  String pageId,
  String text,
  double x,
  double y,
  double width,
  double height,
});

typedef SearchHit = ({
  ScanDocument document,
  List<MarkedRange> titleMarks,
  List<String> pageIds,
  String? excerpt,
  List<MarkedRange> excerptMarks,
});
