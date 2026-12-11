import 'package:flutter_test/flutter_test.dart';
import 'package:kora_scan/app/scan_emblem.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  ScanEmblemPainter painterIn(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<ScanEmblemPainter>()
      .single;

  Widget host(ThemeData theme) =>
      MaterialApp(theme: theme, home: const ScanEmblem());

  testWidgets('the emblem follows the active palette when it changes', (
    tester,
  ) async {
    final lagoon = KoraTheme.light(accent: KoraAccent.lagoon);
    await tester.pumpWidget(host(lagoon));
    expect(
      painterIn(tester).primary,
      lagoon.extension<KoraTokens>()!.colors.primary,
    );

    final dark = KoraTheme.dark(accent: KoraAccent.cobalt);
    await tester.pumpWidget(host(dark));
    await tester.pumpAndSettle();
    final tokens = dark.extension<KoraTokens>()!.colors;
    expect(painterIn(tester).primary, tokens.primary);
    expect(painterIn(tester).ink, tokens.onSurface);
    expect(
      tokens.primary,
      isNot(lagoon.extension<KoraTokens>()!.colors.primary),
    );
  });
}
