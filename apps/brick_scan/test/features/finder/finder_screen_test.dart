import 'dart:async';

import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/finder/data/finder_providers.dart';
import 'package:brick_scan/features/finder/data/memory_finder_repository.dart';
import 'package:brick_scan/features/finder/data/memory_photo_library.dart';
import 'package:brick_scan/features/finder/domain/found_photo.dart';
import 'package:brick_scan/features/finder/presentation/finder_memory_item.dart';
import 'package:brick_scan/features/finder/presentation/finder_screen.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_scan/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();
final _now = DateTime.utc(2026, 12, 9, 12);

DateTime _ago(int days) => _now.subtract(Duration(days: days));

class _World {
  new({
    List<MemoryPhoto> photos = const [],
    PhotoAccess granted = PhotoAccess.full,
    PhotoAccess? current = PhotoAccess.full,
    bool introSeen = true,
    Set<String>? shared,
  }) : library = MemoryPhotoLibrary(
         photos: photos,
         granted: granted,
         current: current,
         shared: shared,
       ),
       intro = MemoryFinderIntroStore(wasSeen: introSeen);

  final MemoryPhotoLibrary library;
  final MemoryFinderIntroStore intro;
  final finder = MemoryFinderRepository();
  final documents = _Documents();
}

class _Documents extends MemoryDocumentRepository {
  final List<List<String>> made = [];

  @override
  Future<Result<ScanDocument, DocumentFailure>> createFromImages({
    required String? folderId,
    required String title,
    required List<String> imagePaths,
  }) {
    made.add(imagePaths);
    return super.createFromImages(
      folderId: folderId,
      title: title,
      imagePaths: imagePaths,
    );
  }
}

Future<void> _open(
  WidgetTester tester,
  _World world, {
  Widget home = const FinderScreen(folderId: null),
  bool stressed = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        finderRepositoryProvider.overrideWithValue(world.finder),
        photoLibraryProvider.overrideWithValue(world.library),
        finderIntroStoreProvider.overrideWithValue(world.intro),
        documentRepositoryProvider.overrideWithValue(world.documents),
        clockProvider.overrideWithValue(() => _now),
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
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, DateTime takenAt) async {
  final target = find.bySemanticsLabel(
    _l10n.finderPhotoLabel(takenAt.toLocal()),
  );
  await tester.ensureVisible(target.first);
  await tester.pumpAndSettle();
  await tester.tap(target.first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the library is asked for only after the explanation', (
    tester,
  ) async {
    final world = _World(introSeen: false, current: null);
    await _open(tester, world);
    expect(find.text(_l10n.finderIntroMessage), findsOneWidget);
    expect(world.library.requests, 0);
    await _tap(tester, _l10n.finderIntroContinue);
    expect(world.library.requests, 1);
    expect(world.intro.wasSeen, isTrue);
    expect(find.text(_l10n.finderStart), findsOneWidget);
  });

  testWidgets('a refused library still leaves picking and settings', (
    tester,
  ) async {
    final world = _World(
      introSeen: false,
      current: null,
      granted: PhotoAccess.denied,
    );
    await _open(tester, world);
    await _tap(tester, _l10n.finderIntroContinue);
    expect(find.text(_l10n.finderDeniedTitle), findsOneWidget);
    expect(find.text(_l10n.finderPickPhotos), findsOneWidget);
    expect(find.text(_l10n.finderStart), findsNothing);
    await _tap(tester, _l10n.finderOpenSettings);
    expect(world.library.settingsOpened, 1);
  });

  testWidgets('only unseen document photos in the range are proposed', (
    tester,
  ) async {
    final world = _World(
      photos: [
        MemoryPhoto('letter', _ago(3)),
        MemoryPhoto('beach', _ago(4), MemoryPhotoKind.scene),
        MemoryPhoto('cloud', _ago(5), MemoryPhotoKind.cloudOnly),
        MemoryPhoto('broken', _ago(6), MemoryPhotoKind.unreadable),
        MemoryPhoto('done', _ago(7)),
        MemoryPhoto('receipt', _ago(60)),
        MemoryPhoto('ancient', _ago(900)),
      ],
    );
    world.finder.imported.add('done');
    await _open(tester, world);
    await _tap(tester, _l10n.finderStart);
    expect(find.text(_l10n.finderFinished(2)), findsOneWidget);
    expect(find.text(_l10n.finderSkipped(2)), findsOneWidget);
    expect(world.library.reads, isNot(contains('done')));
    expect(world.library.reads, isNot(contains('ancient')));
    expect(find.text(_l10n.finderMonth(_ago(3).toLocal())), findsOneWidget);
    expect(find.text(_l10n.finderMonth(_ago(60).toLocal())), findsOneWidget);
    await _tap(tester, _l10n.finderWindowEverything);
    await _tap(tester, _l10n.finderStart);
    expect(find.text(_l10n.finderFinished(3)), findsOneWidget);
  });

  testWidgets('a stopped search keeps its results and resumes where it was', (
    tester,
  ) async {
    final world = _World(
      photos: [
        MemoryPhoto('a', _ago(1)),
        MemoryPhoto('b', _ago(2)),
        MemoryPhoto('c', _ago(3)),
      ],
    );
    world.library
      ..holdAt = 'b'
      ..hold = Completer<void>();
    await _open(tester, world);
    await tester.tap(find.text(_l10n.finderStart));
    await tester.pump();
    await tester.pump();
    expect(find.text(_l10n.finderProgress(1, 3)), findsOneWidget);
    await tester.tap(find.text(_l10n.finderStop));
    world.library.hold?.complete();
    await tester.pumpAndSettle();
    expect(find.text(_l10n.finderProgress(1, 3)), findsOneWidget);
    expect(
      find.bySemanticsLabel(_l10n.finderPhotoLabel(_ago(1).toLocal())),
      findsOneWidget,
    );
    world.library.holdAt = null;
    await _tap(tester, _l10n.finderResume);
    expect(find.text(_l10n.finderFinished(3)), findsOneWidget);
    expect(world.library.reads.where((id) => id == 'a'), hasLength(1));
  });

  testWidgets('picked photos become one document each and are remembered', (
    tester,
  ) async {
    final world = _World(
      photos: [
        MemoryPhoto('a', _ago(1)),
        MemoryPhoto('b', _ago(2)),
        MemoryPhoto('c', _ago(3)),
      ],
    );
    await _open(tester, world);
    await _tap(tester, _l10n.finderStart);
    await _pick(tester, _ago(1));
    await _pick(tester, _ago(2));
    await _tap(tester, _l10n.finderImport(2));
    expect(world.documents.made, [
      ['b.jpg'],
      ['a.jpg'],
    ]);
    expect(world.finder.imported, {'a', 'b'});
    expect(find.text(_l10n.finderImported(2)), findsOneWidget);
    expect(
      find.bySemanticsLabel(_l10n.finderPhotoLabel(_ago(1).toLocal())),
      findsNothing,
    );
    expect(
      find.bySemanticsLabel(_l10n.finderPhotoLabel(_ago(3).toLocal())),
      findsOneWidget,
    );
  });

  testWidgets('picked photos can become one document in date order', (
    tester,
  ) async {
    final world = _World(
      photos: [MemoryPhoto('late', _ago(1)), MemoryPhoto('early', _ago(2))],
    );
    await _open(tester, world);
    await _tap(tester, _l10n.finderStart);
    await _pick(tester, _ago(1));
    await _pick(tester, _ago(2));
    await _tap(tester, _l10n.finderTogether);
    await _tap(tester, _l10n.finderImport(2));
    expect(world.documents.made, [
      ['early.jpg', 'late.jpg'],
    ]);
    expect(world.finder.imported, {'late', 'early'});
  });

  testWidgets(
    'a dismissed photo leaves the results and is not proposed again',
    (tester) async {
      final world = _World(
        photos: [MemoryPhoto('a', _ago(1)), MemoryPhoto('b', _ago(2))],
      );
      await _open(tester, world);
      await _tap(tester, _l10n.finderStart);
      await _pick(tester, _ago(1));
      await _tap(tester, _l10n.finderDismiss);
      expect(world.finder.dismissed, {'a'});
      expect(world.documents.made, isEmpty);
      await _tap(tester, _l10n.finderAfresh);
      expect(find.text(_l10n.finderFinished(1)), findsOneWidget);
    },
  );

  testWidgets('limited access says so and searches only the shared photos', (
    tester,
  ) async {
    final world = _World(
      photos: [MemoryPhoto('a', _ago(1)), MemoryPhoto('b', _ago(2))],
      current: PhotoAccess.limited,
      shared: {'b'},
    );
    await _open(tester, world, stressed: true);
    expect(find.text(_l10n.finderLimitedNote), findsOneWidget);
    await _tap(tester, _l10n.finderStart);
    expect(find.text(_l10n.finderFinished(1)), findsOneWidget);
    await _pick(tester, _ago(2));
    await _tap(tester, _l10n.finderChangeShared);
    expect(world.library.selectionChanges, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clearing the memory is confirmed first and reports the count', (
    tester,
  ) async {
    final world = _World();
    world.finder.imported.add('a');
    world.finder.dismissed.add('b');
    await _open(
      tester,
      world,
      home: const BrickScaffold(title: '', body: FinderMemoryItem()),
    );
    await _tap(tester, _l10n.finderForgetTitle);
    await _tap(tester, _l10n.finderForgetCancel);
    expect(world.finder.imported, {'a'});
    await _tap(tester, _l10n.finderForgetTitle);
    await _tap(tester, _l10n.finderForgetConfirm);
    expect(world.finder.imported, isEmpty);
    expect(world.finder.dismissed, isEmpty);
    expect(find.text(_l10n.finderForgotten(2)), findsOneWidget);
  });
}
