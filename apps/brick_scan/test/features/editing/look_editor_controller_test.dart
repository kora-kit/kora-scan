import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/data/memory_document_repository.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/domain/page_card.dart';
import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/editing/domain/adjust_preview.dart';
import 'package:brick_scan/features/editing/presentation/edit_history.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'editing_harness.dart';

typedef _Editor = ({
  ProviderContainer container,
  LookEditorControllerProvider provider,
  String documentId,
  ScanPage page,
});

Future<_Editor> _open(
  MemoryDocumentRepository repository, {
  int pages = 1,
  void Function(String documentId)? prepare,
}) async {
  final id = await scanOf(repository, pages);
  prepare?.call(id);
  final page = (await detailOf(repository, id)).pages.first;
  final container = ProviderContainer(
    overrides: [documentRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  final provider = lookEditorControllerProvider(id, page.id);
  container
    ..listen(provider, (_, _) {})
    ..listen(editHistoryProvider(id), (_, _) {});
  await container.read(provider.future);
  await pumpEventQueue();
  return (container: container, provider: provider, documentId: id, page: page);
}

LookEditorState _state(_Editor editor) =>
    (editor.container.read(editor.provider).value!
            as Ok<LookEditorState, DocumentFailure>)
        .value;

LookEditorController _notifier(_Editor editor) =>
    editor.container.read(editor.provider.notifier);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('choosing a look changes the preview and leaves the page as it '
      'was', () async {
    final repository = MemoryDocumentRepository();
    final editor = await _open(repository);
    expect(_state(editor).shown.look, editor.page.look);
    await _notifier(editor).choose(PageLook.blackWhite);
    final state = _state(editor);
    expect(state.shown.look, PageLook.blackWhite);
    expect(state.rendering, isFalse);
    expect(state.changed, isTrue);
    final stored = (await detailOf(repository, editor.documentId)).pages.first;
    expect(stored.look, editor.page.look);
  });

  test('every look gets a thumbnail, asked for once, and a look chosen '
      'again is not rendered again', () async {
    final repository = MemoryDocumentRepository();
    final editor = await _open(repository);
    expect(_state(editor).thumbnails.keys, PageLook.values);
    final notifier = _notifier(editor);
    await notifier.choose(PageLook.greyscale);
    await notifier.choose(PageLook.original);
    await notifier.choose(PageLook.greyscale);
    final thumbnails = repository.previews.where(
      (preview) => preview.adjustment == unchangedAdjustment,
    );
    expect(thumbnails.map((preview) => preview.look), PageLook.values);
    final bases = repository.previews.where(
      (preview) => preview.adjustment == null,
    );
    expect(
      bases.where((preview) => preview.look == PageLook.greyscale),
      hasLength(1),
    );
  });

  test('dragging brightness and contrast changes the live picture without '
      'asking the engine or recording an edit', () async {
    final repository = MemoryDocumentRepository();
    final editor = await _open(repository);
    final asked = repository.previews.length;
    final plain = _state(editor).matrix;
    final notifier = _notifier(editor);
    for (final brightness in [10, 25, 40]) {
      notifier.adjust(adjustmentOf(brightness, -15));
    }
    await pumpEventQueue();
    final state = _state(editor);
    expect(state.adjustment, adjustmentOf(40, -15));
    expect(state.matrix, isNot(plain));
    expect(state.matrix, lookMatrix(adjustmentOf(40, -15)));
    expect(repository.previews, hasLength(asked));
    expect(
      editor.container.read(editHistoryProvider(editor.documentId)).undo,
      isEmpty,
    );
    final stored = (await detailOf(repository, editor.documentId)).pages.first;
    expect((stored.brightness, stored.contrast), (0, 0));
  });

  test('done records exactly one edit holding the look, brightness and '
      'contrast, and one undo takes all three back', () async {
    final repository = MemoryDocumentRepository();
    final editor = await _open(repository);
    final notifier = _notifier(editor);
    await notifier.choose(PageLook.greyscale);
    notifier.adjust(adjustmentOf(20, 35));
    expect(await notifier.confirm(), isNull);
    final history = editHistoryProvider(editor.documentId);
    expect(editor.container.read(history).undo, hasLength(1));
    final saved = (await detailOf(repository, editor.documentId)).pages.first;
    expect(
      (saved.look, saved.brightness, saved.contrast),
      (PageLook.greyscale, 20, 35),
    );
    await editor.container.read(history.notifier).undo();
    final undone = (await detailOf(repository, editor.documentId)).pages.first;
    expect(
      (undone.look, undone.brightness, undone.contrast),
      (editor.page.look, 0, 0),
    );
  });

  test('leaving without done, or done with nothing changed, records '
      'nothing', () async {
    final repository = MemoryDocumentRepository();
    final editor = await _open(repository);
    final notifier = _notifier(editor);
    expect(_state(editor).changed, isFalse);
    expect(await notifier.confirm(), isNull);
    await notifier.choose(PageLook.original);
    notifier.adjust(adjustmentOf(-30, 0));
    final history = editHistoryProvider(editor.documentId);
    expect(editor.container.read(history).undo, isEmpty);
    editor.container.invalidate(editor.provider);
    await editor.container.read(editor.provider.future);
    expect(_state(editor).changed, isFalse);
    final stored = (await detailOf(repository, editor.documentId)).pages.first;
    expect((stored.look, stored.brightness), (editor.page.look, 0));
    expect(editor.container.read(history).undo, isEmpty);
  });

  test('used for every page, done changes every scanned page in one edit '
      'and leaves PDF pages alone', () async {
    final repository = MemoryDocumentRepository();
    final editor = await _open(
      repository,
      pages: 3,
      prepare: (id) => repository.makePdfPage(id, 2),
    );
    final before = (await detailOf(repository, editor.documentId)).pages;
    final notifier = _notifier(editor);
    expect(_state(editor).offersEveryPage, isTrue);
    await notifier.choose(PageLook.shadowFree);
    notifier
      ..adjust(adjustmentOf(0, 45))
      ..useForEveryPage(on: true);
    expect(await notifier.confirm(), isNull);
    final after = (await detailOf(repository, editor.documentId)).pages;
    expect([
      for (final page in after.take(2)) (page.look, page.contrast),
    ], everyElement((PageLook.shadowFree, 45)));
    expect(after[2], before[2]);
    final history = editHistoryProvider(editor.documentId);
    expect(editor.container.read(history).undo, hasLength(1));
    await editor.container.read(history.notifier).undo();
    expect((await detailOf(repository, editor.documentId)).pages, before);
  });

  test('a PDF page is refused by name', () async {
    final repository = MemoryDocumentRepository();
    final id = await scanOf(repository, 1);
    repository.makePdfPage(id, 0);
    final page = (await detailOf(repository, id)).pages.first;
    final container = ProviderContainer(
      overrides: [documentRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final result = await container.read(
      lookEditorControllerProvider(id, page.id).future,
    );
    expect(
      result,
      isA<Err<LookEditorState, DocumentFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<DocumentPdfPageFixed>(),
      ),
    );
  });

  test('a look that cannot be previewed is reported and the last picture '
      'stays', () async {
    final repository = MemoryDocumentRepository();
    final editor = await _open(repository);
    repository.previewFailure = const DocumentImageUnreadable();
    await _notifier(editor).choose(PageLook.greyscale);
    final state = _state(editor);
    expect(state.failure, isA<DocumentImageUnreadable>());
    expect(state.shown.look, editor.page.look);
    repository.previewFailure = null;
    await _notifier(editor).choose(PageLook.greyscale);
    expect(_state(editor).failure, isNull);
    expect(_state(editor).shown.look, PageLook.greyscale);
  });

  test('a card sheet is rendered by the engine for each change, and a '
      'value replaced while it worked is skipped', () async {
    final repository = MemoryDocumentRepository();
    final editor = await _open(
      repository,
      prepare: (id) =>
          repository.makeCard(id, const PageCard(paper: PageSize.a4)),
    );
    expect(_state(editor).matrix, isNull);
    final asked = repository.previews.length;
    final notifier = _notifier(editor);
    for (final brightness in [10, 25, 40]) {
      notifier.adjust(adjustmentOf(brightness, 0));
    }
    await pumpEventQueue();
    final rendered = repository.previews.skip(asked);
    expect(rendered.map((preview) => preview.adjustment?.brightness), [10, 40]);
    final state = _state(editor);
    expect(state.shown.adjustment, adjustmentOf(40, 0));
    expect(state.rendering, isFalse);
    expect(
      editor.container.read(editHistoryProvider(editor.documentId)).undo,
      isEmpty,
    );
  });
}
