import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'library_harness.dart';

void main() {
  testWidgets(
    'the first launch shows the promises and start opens the library',
    (tester) async {
      final world = LibraryWorld(welcomed: false);
      await pumpLibrary(tester, world);
      expect(find.text(l10n.libraryWelcomeOffline), findsOneWidget);
      expect(find.text(l10n.libraryWelcomeEncrypted), findsOneWidget);
      expect(find.text(l10n.libraryWelcomeFree), findsOneWidget);
      await tester.tap(find.text(l10n.libraryWelcomeStart));
      await tester.pumpAndSettle();
      expect(find.text(l10n.libraryEmptyTitle), findsOneWidget);
      expect(world.preferences.welcome, isTrue);
    },
  );

  testWidgets('the privacy link on the first launch opens the privacy page', (
    tester,
  ) async {
    await pumpLibrary(tester, LibraryWorld(welcomed: false));
    await tester.tap(find.text(l10n.libraryWelcomePrivacy));
    await tester.pumpAndSettle();
    expect(find.text('privacy-screen'), findsOneWidget);
  });

  testWidgets('the dock has a tools entry that opens the tools hub', (
    tester,
  ) async {
    await pumpLibrary(tester, LibraryWorld());
    await tester.tap(find.bySemanticsLabel(l10n.toolsTitle));
    await tester.pumpAndSettle();
    expect(find.text('tools-screen'), findsOneWidget);
  });

  testWidgets('an empty library offers to scan and to import', (tester) async {
    await pumpLibrary(tester, LibraryWorld());
    expect(find.text(l10n.libraryEmptyTitle), findsOneWidget);
    expect(find.text(l10n.libraryScan), findsWidgets);
    expect(find.text(l10n.libraryImport), findsWidgets);
    expect(pill(l10n.libraryNoFolder), findsNothing);
  });

  testWidgets('All lists documents of every folder and names their folder', (
    tester,
  ) async {
    final world = LibraryWorld(folders: [folder(taxesId, 'Taxes')]);
    await world.add('Loose note');
    await world.add('Tax return', folderId: taxesId);
    await pumpLibrary(tester, world);
    expect(find.text('Loose note'), findsOneWidget);
    expect(find.text('Tax return'), findsOneWidget);
    expect(
      find.descendant(of: card('Tax return'), matching: find.text('Taxes')),
      findsOneWidget,
    );
  });

  testWidgets('a folder pill shows only that folder with its header', (
    tester,
  ) async {
    final world = LibraryWorld(folders: [folder(taxesId, 'Taxes')]);
    await world.add('Loose note');
    await world.add('Tax return', folderId: taxesId);
    await pumpLibrary(tester, world);
    await tester.tap(pill('Taxes'));
    await tester.pumpAndSettle();
    expect(find.text('Loose note'), findsNothing);
    expect(find.text('Tax return'), findsOneWidget);
    expect(find.text(l10n.libraryDocumentCount(1)), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.libraryScanInto('Taxes')),
      findsOneWidget,
    );
    await tester.tap(pill(l10n.libraryNoFolder));
    await tester.pumpAndSettle();
    expect(find.text('Loose note'), findsOneWidget);
    expect(find.text('Tax return'), findsNothing);
  });

  testWidgets('scanning from a folder targets that folder', (tester) async {
    final world = LibraryWorld(folders: [folder(taxesId, 'Taxes')]);
    await pumpLibrary(tester, world);
    await tester.tap(pill('Taxes'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.libraryScanInto('Taxes')));
    await tester.pumpAndSettle();
    expect(find.text('capture-$taxesId'), findsOneWidget);
  });

  testWidgets('tapping a document opens it', (tester) async {
    final world = LibraryWorld();
    final made = await world.add('Lease');
    await pumpLibrary(tester, world);
    await tester.tap(find.text('Lease'));
    await tester.pumpAndSettle();
    expect(find.text('document-${made.id}'), findsOneWidget);
  });

  testWidgets('holding a card offers signing for that document', (
    tester,
  ) async {
    final world = LibraryWorld();
    final made = await world.add('Lease');
    await pumpLibrary(tester, world);
    expect(find.bySemanticsLabel(l10n.libraryMoreFor('Lease')), findsNothing);
    await tester.longPress(find.text('Lease'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.libraryActionMore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.librarySign));
    await tester.pumpAndSettle();
    expect(find.text('sign-${made.id}'), findsOneWidget);
  });

  testWidgets('an unfinished scan is offered for review', (tester) async {
    final world = LibraryWorld();
    for (final path in ['/a.jpg', '/b.jpg']) {
      await world.captures.store(path, folderId: null);
    }
    await pumpLibrary(tester, world);
    expect(find.text(l10n.libraryUnfinished(2)), findsOneWidget);
    expect(find.text(l10n.libraryUnfinishedReview), findsOneWidget);
  });

  testWidgets('a library that cannot be unlocked says so and retry recovers', (
    tester,
  ) async {
    final world = LibraryWorld();
    world.vault.loadFailure = const VaultLocked();
    await pumpLibrary(tester, world);
    expect(find.text(l10n.libraryCannotOpenKey), findsOneWidget);
    world.vault.loadFailure = null;
    await tester.tap(find.text(l10n.libraryTryAgain));
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryEmptyTitle), findsOneWidget);
  });

  testWidgets('data from a newer version offers no retry', (tester) async {
    final world = LibraryWorld();
    world.vault.loadFailure = const VaultNewerData();
    await pumpLibrary(tester, world);
    expect(find.text(l10n.libraryCannotOpenNewer), findsOneWidget);
    expect(find.text(l10n.libraryTryAgain), findsNothing);
  });

  testWidgets(
    'large text, dark theme and right to left render without errors',
    (tester) async {
      final world = LibraryWorld(folders: [folder(taxesId, 'Taxes')]);
      await world.add(
        'A rather long document title that has to wrap',
        folderId: taxesId,
      );
      await pumpLibrary(tester, world, stressed: true);
      expect(tester.takeException(), isNull);
      expect(find.byType(BrickCard), findsOneWidget);
    },
  );
}
