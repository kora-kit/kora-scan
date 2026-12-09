import 'package:brick_scan/features/documents/domain/scan_document.dart';

typedef MarkedRange = ({int start, int length});

typedef SearchHit = ({
  ScanDocument document,
  List<MarkedRange> titleMarks,
  List<String> pageIds,
  String? excerpt,
  List<MarkedRange> excerptMarks,
});
