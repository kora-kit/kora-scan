import 'dart:async';

import 'package:brick_scan/features/library/data/library_providers.dart';
import 'package:brick_scan/features/library/data/memory_library_preferences.dart';
import 'package:brick_scan/features/text/data/memory_text_repository.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:brick_scan/features/text/presentation/text_status_strip.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'text_harness.dart';

const _strip = BrickScaffold(body: TextStatusStrip(documentId: 'd1'));

void main() {
  test('documents left unfinished are read one after another', () async {
    final repository = MemoryTextRepository(
      documents: {
        'done': [PageTextState.done],
        'new': [PageTextState.none],
        'stopped': [PageTextState.stopped],
        'half': [PageTextState.done, PageTextState.queued],
      },
    );
    final container = ProviderContainer(
      overrides: [textRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(textQueueProvider.notifier).resumePending();
    expect(repository.recognised, ['new', 'half']);
    expect(repository.documents['stopped'], [PageTextState.stopped]);
    expect(container.read(textQueueProvider), isNull);
  });

  test('with automatic reading off nothing left unfinished is read', () async {
    final repository = MemoryTextRepository(
      documents: {
        'new': [PageTextState.none],
      },
    );
    final container = ProviderContainer(
      overrides: [
        textRepositoryProvider.overrideWithValue(repository),
        libraryPreferencesProvider.overrideWithValue(
          MemoryLibraryPreferences(autoRead: false),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(textQueueProvider.notifier).resumePending();
    expect(repository.recognised, isEmpty);
    await container.read(textQueueProvider.notifier).read('new');
    expect(repository.recognised, ['new']);
  });

  testWidgets('a stopped document resumes and ends up read', (tester) async {
    final repository = MemoryTextRepository(
      documents: {
        'd1': [PageTextState.done, PageTextState.stopped],
      },
    );
    await pumpText(tester, repository, _strip);
    expect(
      find.text(textL10n.textStopped(textL10n.textPagesRead(1, 2))),
      findsOneWidget,
    );
    await tester.tap(find.text(textL10n.textResume));
    await tester.pumpAndSettle();
    expect(find.text(textL10n.textDone), findsOneWidget);
  });

  testWidgets('reading shows pages done and can be stopped', (tester) async {
    final repository = MemoryTextRepository(
      documents: {
        'd1': [PageTextState.none, PageTextState.none],
      },
    )..gate = Completer<void>();
    await pumpText(tester, repository, _strip);
    await tester.tap(find.text(textL10n.textRead));
    await tester.pump();
    repository.report(1, 2);
    await tester.pump();
    await tester.pump();
    expect(find.text(textL10n.textReading), findsOneWidget);

    await tester.tap(find.text(textL10n.textStop));
    await tester.pump();
    expect(repository.cancelled, hasLength(1));
    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(
      find.text(textL10n.textStopped(textL10n.textPagesRead(0, 2))),
      findsOneWidget,
    );
  });

  testWidgets('pages that failed can be tried again', (tester) async {
    final repository = MemoryTextRepository(
      documents: {
        'd1': [PageTextState.done, PageTextState.failed],
      },
    );
    await pumpText(tester, repository, _strip, stressed: true);
    expect(find.text(textL10n.textFailed(1)), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(textL10n.textRetry));
    await tester.pumpAndSettle();
    expect(find.text(textL10n.textDone), findsOneWidget);
  });
}
