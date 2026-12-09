import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class RecognitionPages extends StatelessWidget {
  const new({required this.summary, required this.onOpen, super.key});

  final TextSummary summary;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickListSection(
      header: l10n.documentRecognitionPages,
      children: [
        for (final (index, page) in summary.pages.indexed)
          BrickListItem(
            title: l10n.pageLabel(index + 1),
            trailing: _StateBadge(state: page.state),
            onTap: () => onOpen(page.pageId),
          ),
      ],
    );
  }
}

class _StateBadge extends StatelessWidget {
  const new({required this.state});

  final PageTextState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, tone) = switch (state) {
      PageTextState.done => (l10n.documentReadReady, BrickBadgeTone.success),
      PageTextState.running => (l10n.documentReadRunning, BrickBadgeTone.info),
      PageTextState.queued ||
      PageTextState.none => (l10n.documentReadWaiting, BrickBadgeTone.neutral),
      PageTextState.stopped => (
        l10n.documentReadStopped,
        BrickBadgeTone.neutral,
      ),
      PageTextState.failed => (l10n.documentReadFailed, BrickBadgeTone.warning),
    };
    return BrickBadge(label: label, tone: tone);
  }
}
