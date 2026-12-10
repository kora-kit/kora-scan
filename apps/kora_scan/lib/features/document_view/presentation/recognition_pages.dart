import 'package:kora_scan/features/text/domain/text_summary.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class RecognitionPages extends StatelessWidget {
  const new({required this.summary, required this.onOpen, super.key});

  final TextSummary summary;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return KoraListSection(
      header: l10n.documentRecognitionPages,
      children: [
        for (final (index, page) in summary.pages.indexed)
          KoraListItem(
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
      PageTextState.done => (l10n.documentReadReady, KoraBadgeTone.success),
      PageTextState.running => (l10n.documentReadRunning, KoraBadgeTone.info),
      PageTextState.queued ||
      PageTextState.none => (l10n.documentReadWaiting, KoraBadgeTone.neutral),
      PageTextState.stopped => (
        l10n.documentReadStopped,
        KoraBadgeTone.neutral,
      ),
      PageTextState.failed => (l10n.documentReadFailed, KoraBadgeTone.warning),
    };
    return KoraBadge(label: label, tone: tone);
  }
}
