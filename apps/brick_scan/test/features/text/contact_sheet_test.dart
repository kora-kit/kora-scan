import 'package:brick_scan/features/documents/presentation/document_title_sheet.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/contact_card.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/presentation/contact_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../export/export_harness.dart';
import 'text_harness.dart';

const _card = ContactCard(
  name: 'Amelia Hartwell',
  organisation: 'Northwind Traders',
  phones: ['+44 20 7946 0958', '+44 7700 900123'],
  emails: ['amelia@northwind.example'],
);

Future<void> _open(
  WidgetTester tester,
  MemoryTextRepository repository,
  ExportTargetSpy target, {
  bool rename = false,
  bool stressed = false,
}) async {
  tester.view.physicalSize = const Size(1200, 3600);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        textRepositoryProvider.overrideWithValue(repository),
        exportTargetProvider.overrideWithValue(target),
      ],
      child: MaterialApp(
        theme: stressed ? BrickTheme.dark() : BrickTheme.light(),
        builder: stressed
            ? (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
              )
            : null,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en', 'GB')],
        home: Builder(
          builder: (context) => BrickScaffold(
            body: BrickButton(
              label: 'open',
              onPressed: () => rename
                  ? DocumentTitleSheet.show(context, exportedDocument)
                  : ContactSheet.show(context, exportedDocument),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the proposed contact can be corrected and is shared as a file', (
    tester,
  ) async {
    final repository = MemoryTextRepository(proposal: _card);
    final target = ExportTargetSpy();
    await _open(tester, repository, target);
    await tester.enterText(
      find.byType(EditableText).first,
      'Amelia Hartwell-Reed',
    );
    await tester.ensureVisible(find.text(textL10n.contactShare));
    await tester.tap(find.text(textL10n.contactShare));
    await tester.pumpAndSettle();

    final written = repository.written.single;
    expect(written.contact.name, 'Amelia Hartwell-Reed');
    expect(written.contact.phones, _card.phones);
    expect(written.destination, '/private/Amelia Hartwell-Reed.vcf');
    expect(target.shared.single.$1, [written.destination]);
    expect(target.shared.single.$2, 'text/vcard');
    expect(target.released, ['/private']);
    expect(find.text(textL10n.contactTitle), findsNothing);
  });

  testWidgets('a card whose text is not read yet says what to do', (
    tester,
  ) async {
    await _open(tester, MemoryTextRepository(), ExportTargetSpy());
    expect(find.text(textL10n.textFailureNotRead), findsOneWidget);
    expect(find.text(textL10n.contactShare), findsNothing);
  });

  testWidgets('a refused contact stays open with the reason, unshared', (
    tester,
  ) async {
    final repository = MemoryTextRepository(proposal: const ContactCard())
      ..failure = const TextContactEmpty();
    final target = ExportTargetSpy();
    await _open(tester, repository, target, stressed: true);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text(textL10n.contactShare));
    await tester.tap(find.text(textL10n.contactShare));
    await tester.pumpAndSettle();
    expect(find.text(textL10n.textFailureContactEmpty), findsOneWidget);
    expect(target.shared, isEmpty);
    expect(target.released, ['/private']);
  });

  testWidgets('a suggested title fills the field and is not saved by itself', (
    tester,
  ) async {
    final repository = MemoryTextRepository(
      ideas: (
        headings: ['Electricity statement', 'Account summary'],
        date: DateTime(2026, 12, 31),
      ),
    );
    await _open(tester, repository, ExportTargetSpy(), rename: true);
    expect(find.byType(BrickChip), findsNWidgets(3));
    final dated = textL10n.titleIdeaDated(
      'Electricity statement',
      DateTime(2026, 12, 31),
    );
    expect(dated, contains('2026'));
    await tester.tap(find.text(dated));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      dated,
    );
    expect(find.text(textL10n.documentRenameTitle), findsOneWidget);
  });
}
