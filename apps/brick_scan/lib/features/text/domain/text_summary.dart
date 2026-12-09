enum PageTextState { none, queued, running, done, stopped, failed }

typedef PageText = ({String pageId, PageTextState state});

enum TextStage { none, waiting, reading, done, stopped, failed }

class TextSummary {
  const new(this.pages);

  final List<PageText> pages;

  int get total => pages.length;

  int get done => _count(PageTextState.done);

  int get failed => _count(PageTextState.failed);

  List<String> get failedPages => [
    for (final page in pages)
      if (page.state == PageTextState.failed) page.pageId,
  ];

  TextStage get stage {
    if (pages.isEmpty) return TextStage.none;
    if (_count(PageTextState.running) > 0) return TextStage.reading;
    if (_count(PageTextState.queued) > 0) return TextStage.waiting;
    if (_count(PageTextState.stopped) > 0) return TextStage.stopped;
    if (failed > 0) return TextStage.failed;
    if (done == total) return TextStage.done;
    return TextStage.none;
  }

  int _count(PageTextState state) =>
      pages.where((page) => page.state == state).length;
}
