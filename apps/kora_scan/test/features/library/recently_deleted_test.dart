import 'package:flutter_test/flutter_test.dart';

import 'library_harness.dart';

void main() {
  testWidgets(
    'several deleted documents are restored together to their folders',
    (tester) async {
      final world = LibraryWorld(folders: [folder(taxesId, 'Taxes')]);
      final taxed = await world.add('Tax return', folderId: taxesId);
      final loose = await world.add('Loose note');
      final kept = await world.add('Old letter');
      await world.library.deleteDocuments([taxed.id, loose.id, kept.id]);
      await pumpLibrary(tester, world);
      await tester.tap(find.bySemanticsLabel(l10n.libraryMoreOptions));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.libraryRecentlyDeletedCount(3)));
      await tester.pumpAndSettle();
      expect(find.text(l10n.libraryTrashLead(30)), findsOneWidget);
      await tester.tap(find.text(l10n.libraryTrashSelect));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tax return'));
      await tester.tap(find.text('Loose note'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.libraryTrashRestoreSelected(2)));
      await tester.pumpAndSettle();
      expect(find.text(l10n.libraryTrashRestored(2)), findsOneWidget);
      expect(world.folderOf(taxed.id), taxesId);
      expect(world.trash.holds(loose.id), isFalse);
      expect(world.trash.holds(kept.id), isTrue);
      expect(find.text('Old letter'), findsOneWidget);
    },
  );
}
