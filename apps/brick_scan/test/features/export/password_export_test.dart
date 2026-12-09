import 'package:brick_scan/features/export/data/memory_export_repository.dart';
import 'package:brick_scan/features/export/domain/export_password.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'export_harness.dart';

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.enterText(
    find.ancestor(of: find.text(label), matching: find.byType(BrickInput)),
    text,
  );
  await tester.pumpAndSettle();
}

Future<void> _tapExport(WidgetTester tester) async {
  await tester.ensureVisible(find.text(exportL10n.exportAction));
  await tester.tap(find.text(exportL10n.exportAction));
  await tester.pumpAndSettle();
}

void main() {
  test('a password must be typed twice the same and fit the format', () {
    expect(passwordProblem('', ''), PasswordProblem.empty);
    expect(passwordProblem('tulip', 'tulips'), PasswordProblem.mismatch);
    expect(passwordProblem('é' * 64, 'é' * 64), PasswordProblem.tooLong);
    expect(passwordProblem('tulip', 'tulip'), isNull);
  });

  testWidgets('a protected export waits for two matching passwords', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tester.tap(find.text(exportL10n.exportPasswordProtect));
    await tester.pumpAndSettle();
    expect(find.text(exportL10n.exportPasswordWarning), findsOneWidget);
    await _tapExport(tester);
    expect(repository.exports, isEmpty);
    await _type(tester, exportL10n.exportPassword, 'tulip-7');
    await _type(tester, exportL10n.exportPasswordRepeat, 'tulip-8');
    expect(find.text(exportL10n.exportPasswordMismatch), findsOneWidget);
    await _tapExport(tester);
    expect(repository.exports, isEmpty);
    await _type(tester, exportL10n.exportPasswordRepeat, 'tulip-7');
    await _tapExport(tester);
    expect(repository.exports.single.protected, isTrue);
    expect(target.shared, hasLength(1));
  });

  testWidgets('the password is forgotten once the sheet closes', (
    tester,
  ) async {
    final repository = MemoryExportRepository();
    final target = ExportTargetSpy();
    await openExportSheet(tester, repository, target);
    await tester.tap(find.text(exportL10n.exportPasswordProtect));
    await tester.pumpAndSettle();
    await _type(tester, exportL10n.exportPassword, 'tulip-7');
    await _type(tester, exportL10n.exportPasswordRepeat, 'tulip-7');
    await _tapExport(tester);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(exportL10n.exportPasswordOff), findsOneWidget);
    await _tapExport(tester);
    expect(repository.exports.last.protected, isFalse);
  });
}
