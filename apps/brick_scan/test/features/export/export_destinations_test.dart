import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/print/domain/page_printer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_harness.dart';

void main() {
  testWidgets('saving to files says how large the saved file is', (
    tester,
  ) async {
    final target = ExportTargetSpy();
    await openExportSheet(tester, MemoryExportRepository(), target);
    await tapAndWatch(tester, exportL10n.exportSave);
    expect(target.saved.single.$1, ['/private/Lease 2026.pdf']);
    expect(target.shared, isEmpty);
    expect(find.text(exportL10n.exportSaved(2.5)), findsOneWidget);
    expect(target.released, ['/private']);
    await tester.pumpAndSettle();
  });

  testWidgets('a save dialog closed without saving keeps the options', (
    tester,
  ) async {
    final target = ExportTargetSpy()..saveAnswer = const SaveDismissed();
    await openExportSheet(tester, MemoryExportRepository(), target);
    await tapText(tester, exportL10n.exportSave);
    expect(find.text(exportL10n.exportSave), findsOneWidget);
    expect(find.text(exportL10n.exportFailureNotWritten), findsNothing);
  });

  testWidgets('printing leaves the password out and goes to the printer', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    final printer = PrinterSpy();
    await openExportSheet(
      tester,
      repository,
      ExportTargetSpy(),
      printer: printer,
    );
    await tapText(tester, exportL10n.exportPasswordRow);
    await typeInto(tester, exportL10n.exportPassword, 'tulip-7');
    await typeInto(tester, exportL10n.exportPasswordRepeat, 'tulip-7');
    await tapText(tester, exportL10n.exportPasswordUse);
    expect(find.text(exportL10n.exportPrintNote), findsOneWidget);
    await tapText(tester, exportL10n.exportPrint);
    expect(repository.exports.single.protected, isFalse);
    expect(printer.printed, [exportedTitle]);
  });

  testWidgets('a device without printing says so', (tester) async {
    await openExportSheet(
      tester,
      MemoryExportRepository(),
      ExportTargetSpy(),
      printer: PrinterSpy(PrintHandOff.unavailable),
    );
    await tapAndWatch(tester, exportL10n.exportPrint);
    expect(find.text(exportL10n.exportNoPrinter), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('several documents are shared together, one file each', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    final target = ExportTargetSpy();
    await openExportSheet(
      tester,
      repository,
      target,
      titles: ['Lease', 'Lease', 'Bill'],
    );
    expect(find.text(exportL10n.exportDocumentsTitle(3)), findsOneWidget);
    expect(find.text(exportL10n.exportFileName), findsNothing);
    expect(find.text(exportL10n.exportPrint), findsNothing);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.exports, hasLength(3));
    expect(target.shared.single.$1, [
      '/private/Lease.pdf',
      '/private/Lease 2.pdf',
      '/private/Bill.pdf',
    ]);
    expect(target.shared.single.$2, pdfMimeType);
  });
}
