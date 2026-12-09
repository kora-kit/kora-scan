import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/features/text/presentation/found_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FoundPage extends ConsumerWidget {
  const new({required this.matches, required this.focused, super.key});

  final List<FoundMatch> matches;
  final int focused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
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
                      painter: _MatchPainter(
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

class _MatchPainter extends CustomPainter {
  const new({
    required this.lines,
    required this.focused,
    required this.color,
    required this.width,
    required this.focusedWidth,
  });

  final List<FoundLine> lines;
  final FoundLine focused;
  final Color color;
  final double width;
  final double focusedWidth;

  @override
  void paint(Canvas canvas, Size size) {
    for (final line in lines) {
      canvas.drawRect(
        Rect.fromLTWH(
          line.x * size.width,
          line.y * size.height,
          line.width * size.width,
          line.height * size.height,
        ).inflate(width),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = line == focused ? focusedWidth : width,
      );
    }
  }

  @override
  bool shouldRepaint(_MatchPainter old) =>
      old.lines != lines || old.focused != focused || old.color != color;
}
