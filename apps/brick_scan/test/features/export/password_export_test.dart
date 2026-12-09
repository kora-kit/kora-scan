import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_password.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_harness.dart';

void main() {
  test('a password must be typed twice the same and fit the format', () {
    expect(passwordProblem('', ''), PasswordProblem.empty);
    expect(passwordProblem('tulip', 'tulips'), PasswordProblem.mismatch);
    expect(passwordProblem('é' * 64, 'é' * 64), PasswordProblem.tooLong);
    expect(passwordProblem('tulip', 'tulip'), isNull);
  });

  testWidgets('a password is used only after it is typed twice the same', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    await openExportSheet(tester, repository, ExportTargetSpy());
    await tapText(tester, exportL10n.exportPasswordRow);
    expect(find.text(exportL10n.exportPasswordWarning), findsOneWidget);
    await typeInto(tester, exportL10n.exportPassword, 'tulip-7');
    await typeInto(tester, exportL10n.exportPasswordRepeat, 'tulip-8');
    expect(find.text(exportL10n.exportPasswordMismatch), findsOneWidget);
    await tapText(tester, exportL10n.exportPasswordUse);
    expect(find.text(exportL10n.exportPasswordRepeat), findsOneWidget);
    await typeInto(tester, exportL10n.exportPasswordRepeat, 'tulip-7');
    await tapText(tester, exportL10n.exportPasswordUse);
    expect(find.text(exportL10n.exportPasswordSet), findsOneWidget);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.exports.single.protected, isTrue);
  });

  testWidgets('a removed password is not used', (tester) async {
    final repository = MemoryExportRepository();
    await openExportSheet(tester, repository, ExportTargetSpy());
    await tapText(tester, exportL10n.exportPasswordRow);
    await typeInto(tester, exportL10n.exportPassword, 'tulip-7');
    await typeInto(tester, exportL10n.exportPasswordRepeat, 'tulip-7');
    await tapText(tester, exportL10n.exportPasswordUse);
    await tester.tap(find.bySemanticsLabel(exportL10n.exportPasswordRemove));
    await tester.pumpAndSettle();
    expect(find.text(exportL10n.exportPasswordOff), findsOneWidget);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.exports.single.protected, isFalse);
  });

  testWidgets('the password is forgotten once the sheet closes', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    await openExportSheet(tester, repository, ExportTargetSpy());
    await tapText(tester, exportL10n.exportPasswordRow);
    await typeInto(tester, exportL10n.exportPassword, 'tulip-7');
    await typeInto(tester, exportL10n.exportPasswordRepeat, 'tulip-7');
    await tapText(tester, exportL10n.exportPasswordUse);
    await tapText(tester, exportL10n.exportShare);
    await tapText(tester, 'open');
    expect(find.text(exportL10n.exportPasswordOff), findsOneWidget);
    await tapText(tester, exportL10n.exportShare);
    expect(repository.exports.last.protected, isFalse);
  });
}
