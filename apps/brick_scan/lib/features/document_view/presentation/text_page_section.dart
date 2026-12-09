import 'package:brick_scan/features/document_view/domain/page_reading.dart';
import 'package:brick_scan/features/document_view/presentation/document_view_text.dart';
import 'package:brick_scan/features/text/domain/page_line.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class TextPageSection extends StatelessWidget {
  const new({
    required this.reading,
    required this.count,
    required this.onOpen,
    super.key,
  });

  final PageReading reading;
  final int count;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final number = reading.page.position + 1;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectionContainer.disabled(
            child: BrickSectionHeader(
              title: l10n.documentPageOf(number, count),
              detail: reading.state == ReadState.ready
                  ? null
                  : l10n.readState(reading.state),
              actionLabel: l10n.documentOpenPage,
              onAction: onOpen,
            ),
          ),
          if (reading.lines.isEmpty)
            SelectionContainer.disabled(
              child: Text(
                reading.state == ReadState.ready
                    ? l10n.documentPageNoText
                    : l10n.readState(reading.state),
                style: tokens.typography.body.copyWith(
                  color: tokens.colors.muted,
                ),
              ),
            ),
          for (final line in reading.lines) _Line(line: line),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const new({required this.line});

  final PageLine line;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final style = tokens.typography.body.copyWith(
      color: tokens.colors.onSurface,
    );
    if (!line.unsure) return Text(line.text, style: style);
    final l10n = AppLocalizations.of(context);
    return SelectionContainer.disabled(
      child: Semantics(
        label: l10n.documentUnsureLine(line.text),
        child: ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.help_outline_rounded,
                size: tokens.typography.body.fontSize,
                color: tokens.colors.warning,
              ),
              SizedBox(width: tokens.spacing.xs),
              Expanded(
                child: Text(
                  l10n.documentUnsureLine(line.text),
                  style: style.copyWith(color: tokens.colors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
