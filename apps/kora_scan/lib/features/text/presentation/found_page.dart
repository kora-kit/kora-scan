import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/documents/presentation/page_preview.dart';
import 'package:kora_scan/features/text/presentation/found_controller.dart';
import 'package:kora_scan/features/text/presentation/match_painter.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class FoundPage extends ConsumerWidget {
  const new({required this.matches, required this.focused, super.key});

  final List<FoundMatch> matches;
  final int focused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    final current = matches[focused];
    final onPage = [
      for (final match in matches)
        if (match.page.id == current.page.id) match.line,
    ];
    final bytes = switch (ref.watch(pagePreviewProvider(current.page))) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    return Semantics(
      liveRegion: true,
      label: l10n.foundOnPage(
        onPage.length,
        onPage.indexOf(current.line) + 1,
        current.line.text,
      ),
      child: Center(
        child: bytes == null
            ? Icon(Icons.description_outlined, color: tokens.colors.muted)
            : Stack(
                children: [
                  Image.memory(bytes, gaplessPlayback: true),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: MatchPainter(
                        lines: onPage,
                        focused: current.line,
                        color: tokens.colors.primary,
                        width: tokens.spacing.xxs,
                        focusedWidth: tokens.spacing.xs,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
