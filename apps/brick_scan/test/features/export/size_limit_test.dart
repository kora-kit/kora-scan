import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/size_limit.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_harness.dart';

Future<void> _limit(WidgetTester tester, String text) async {
  await tester.enterText(
    find.ancestor(
      of: find.text(exportL10n.exportSizeLimit),
      matching: find.byType(BrickInput),
    ),
    text,
  );
  await tester.pumpAndSettle();
}

void main() {
  test('a limit is read in megabytes with either decimal mark', () {
    expect((SizeLimit.parse('1,5') as SizeLimitBytes).bytes, 1500000);
    expect((SizeLimit.parse(' 2 ') as SizeLimitBytes).bytes, 2000000);
    expect(SizeLimit.parse(''), isA<NoSizeLimit>());
    expect(SizeLimit.parse('two'), isA<UnreadableSizeLimit>());
    expect(SizeLimit.parse('-1'), isA<UnreadableSizeLimit>());
    expect(SizeLimit.parse('0.01'), isA<TooSmallSizeLimit>());
  });

  testWidgets('a typed limit goes with the export and a bad one blocks it', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await _limit(tester, 'lots');
    expect(find.text(exportL10n.exportSizeLimitUnreadable), findsOneWidget);
    await tester.tap(find.text(exportL10n.exportAction));
    await tester.pumpAndSettle();
    expect(repository.exports, isEmpty);
    await _limit(tester, '2');
    await tester.tap(find.text(exportL10n.exportAction));
    await tester.pumpAndSettle();
    expect(repository.exports.single.targetBytes, 2000000);
    expect(target.shared, hasLength(1));
  });

  testWidgets('a file over the limit is shared only if the person agrees', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await _limit(tester, '0.5');
    await tester.tap(find.text(exportL10n.exportAction));
    await tester.pumpAndSettle();
    expect(find.text(exportL10n.exportOverTargetTitle), findsOneWidget);
    expect(target.shared, isEmpty);
    await tester.tap(find.text(exportL10n.exportOverTargetCancel));
    await tester.pumpAndSettle();
    expect(target.shared, isEmpty);
    expect(target.released, ['/private']);
    await tester.tap(find.text(exportL10n.exportAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(exportL10n.exportOverTargetShare));
    await tester.pumpAndSettle();
    expect(target.shared, hasLength(1));
    expect(target.released, ['/private', '/private']);
  });
}
