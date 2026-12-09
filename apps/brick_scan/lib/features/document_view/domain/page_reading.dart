import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/text/domain/page_line.dart';

enum ReadState { ready, waiting, stopped, failed }

typedef PageReading = ({ScanPage page, ReadState state, List<PageLine> lines});

typedef JoinedText = ({String text, int leftOut, int unfinished});

JoinedText joinReadings(List<PageReading> readings) {
  final pages = <String>[];
  var leftOut = 0;
  var unfinished = 0;
  for (final reading in readings) {
    if (reading.state != ReadState.ready) unfinished++;
    final sure = [
      for (final line in reading.lines)
        if (!line.unsure) line.text,
    ];
    leftOut += reading.lines.length - sure.length;
    if (sure.isNotEmpty) pages.add(sure.join('\n'));
  }
  return (text: pages.join('\n\n'), leftOut: leftOut, unfinished: unfinished);
}

bool anyText(List<PageReading> readings) =>
    readings.any((reading) => reading.lines.any((line) => !line.unsure));
