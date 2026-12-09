import 'package:brick_scan/features/document_view/domain/document_tool.dart';
import 'package:brick_scan/features/document_view/domain/page_reading.dart';
import 'package:brick_scan/features/document_view/domain/title_rules.dart';
import 'package:brick_scan/features/document_view/domain/zoom.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/text/domain/page_line.dart';
import 'package:flutter_test/flutter_test.dart';

DocumentShape _shape({int pages = 3, bool text = true}) => (
  pageCount: pages,
  columns: 2,
  anyText: text,
  pending: const <DocumentTool>{},
);

PageLine _line(String text, {bool unsure = false}) =>
    (text: text, unsure: unsure, x: 0, y: 0, width: 1, height: 0.1);

ScanPage _page(int position) => ScanPage(
  id: 'p$position',
  position: position,
  width: 1000,
  height: 1400,
  corners: null,
  look: PageLook.original,
  quarterTurns: 0,
);

void main() {
  test('every tool is offered on an ordinary scan', () {
    for (final tool in barTools) {
      expect(toolBlock(tool, _shape()), isNull, reason: tool.name);
    }
  });

  test('splitting a one-page scan is blocked with its reason', () {
    expect(toolBlock(DocumentTool.split, _shape(pages: 1)), ToolBlock.onePage);
  });

  test('pages cannot be added past the page limit', () {
    expect(
      toolBlock(DocumentTool.addPages, _shape(pages: maxDocumentPages)),
      ToolBlock.pageLimit,
    );
  });

  test('copying text waits until some text is read', () {
    expect(
      toolBlock(DocumentTool.copyText, _shape(text: false)),
      ToolBlock.noTextYet,
    );
  });

  test('copied text leaves out unsure lines and counts them', () {
    final joined = joinReadings([
      (
        page: _page(0),
        state: ReadState.ready,
        lines: [_line('Rent'), _line('8#x', unsure: true)],
      ),
      (page: _page(1), state: ReadState.waiting, lines: [_line('Deposit')]),
    ]);
    expect(joined.text, 'Rent\n\nDeposit');
    expect(joined.leftOut, 1);
    expect(joined.unfinished, 1);
  });

  test('a page photographed at higher resolution zooms further', () {
    double zoomFor(int side) => maxZoom(
      imageWidth: side,
      imageHeight: side,
      boxWidth: 400,
      boxHeight: 400,
      devicePixelRatio: 2,
    );
    expect(zoomFor(4000), greaterThan(zoomFor(1000)));
    expect(zoomFor(100), greaterThanOrEqualTo(1));
  });

  test('a title must have text and stay within 80 characters', () {
    expect(titleProblem('   '), TitleProblem.empty);
    expect(titleProblem('a' * 81), TitleProblem.tooLong);
    expect(titleProblem(' Lease '), isNull);
  });
}
