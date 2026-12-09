import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/size_limit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_harness.dart';

Future<void> _fitUnder(WidgetTester tester, String text) async {
  await tapText(tester, exportL10n.exportFileSize);
  await tapText(tester, exportL10n.exportFitUnder);
  await typeInto(tester, exportL10n.exportFitUnderLabel, text);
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

  testWidgets('a ready size fills the limit and goes with the export', (
    tester,
  ) async {
    final repository = MemoryExportRepository(smallestBytes: 1);
    await openExportSheet(tester, repository, ExportTargetSpy());
    await tapText(tester, exportL10n.exportFileSize);
    await tapText(tester, exportL10n.exportFitUnder);
    await tapText(tester, exportL10n.exportReadySize(5));
    await tapText(tester, exportL10n.exportDone);
    expect(find.text(exportL10n.exportUnderSize(5)), findsOneWidget);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.exports.single.targetBytes, 5000000);
  });

  testWidgets('a limit that cannot be read keeps the size choice open', (
    tester,
  ) async {
    await openExportSheet(tester, MemoryExportRepository(), ExportTargetSpy());
    await _fitUnder(tester, 'two');
    expect(find.text(exportL10n.exportSizeLimitUnreadable), findsOneWidget);
    await tapText(tester, exportL10n.exportDone);
    expect(find.text(exportL10n.exportFitUnderLabel), findsOneWidget);
  });

  testWidgets('a file over the limit is shared only if the person agrees', (
    tester,
  ) async {
    final target = ExportTargetSpy();
    await openExportSheet(tester, MemoryExportRepository(), target);
    await _fitUnder(tester, '0.5');
    await tapText(tester, exportL10n.exportDone);
    await tapText(tester, exportL10n.exportShare);
    expect(find.text(exportL10n.exportOverTargetTitle), findsOneWidget);
    expect(target.shared, isEmpty);
    await tapText(tester, exportL10n.exportOverTargetCancel);
    expect(target.shared, isEmpty);
    expect(target.released, ['/private']);
    await tapText(tester, exportL10n.exportShare);
    await tapText(tester, exportL10n.exportOverTargetShare);
    expect(target.shared, hasLength(1));
    expect(target.released, ['/private', '/private']);
  });
}
