import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:brick_scan/app/clock.dart';
import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/finder/data/finder_providers.dart';
import 'package:brick_scan/features/finder/domain/finder_failure.dart';
import 'package:brick_scan/features/finder/domain/found_photo.dart';
import 'package:brick_scan/features/finder/presentation/finder_state.dart';
import 'package:brick_scan/features/text/presentation/text_queue.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:brick_scan/features/finder/presentation/finder_state.dart';

part 'finder_controller.g.dart';

const _pageLength = 40;

@riverpod
class FinderController extends _$FinderController {
  int _cursor = 0;
  int _run = 0;
  DateTime? _since;

  @override
  FinderState build(String? folderId) {
    unawaited(Future.microtask(_open));
    return const FinderState();
  }

  FinderStage _stageFor(PhotoAccess access) =>
      access == PhotoAccess.denied ? FinderStage.denied : FinderStage.ready;

  Future<void> _open() async {
    if (!await ref.read(finderIntroStoreProvider).seen()) {
      if (ref.mounted) state = state.copyWith(stage: FinderStage.intro);
      return;
    }
    await recheck();
  }

  Future<void> recheck() async {
    final access = await ref.read(photoLibraryProvider).access();
    if (!ref.mounted) return;
    state = state.copyWith(stage: _stageFor(access), access: access);
  }

  Future<void> begin() async {
    await ref.read(finderIntroStoreProvider).markSeen();
    final access = await ref.read(photoLibraryProvider).request();
    if (!ref.mounted) return;
    state = state.copyWith(stage: _stageFor(access), access: access);
  }

  Future<void> changeSelection() async {
    await ref.read(photoLibraryProvider).changeSelection();
    await recheck();
  }

  Future<void> openSettings() => ref.read(photoLibraryProvider).openSettings();

  void useWindow(FinderWindow window) {
    if (state.busy || window == state.window) return;
    _reset();
    state = state.copyWith(window: window);
  }

  void _reset() {
    _cursor = 0;
    _since = null;
    state = state.copyWith(
      started: false,
      finished: false,
      checked: 0,
      total: 0,
      skipped: 0,
      results: const [],
      selected: const {},
      failure: null,
    );
  }

  void stop() {
    _run += 1;
    if (state.searching) state = state.copyWith(searching: false);
  }

  Future<void> search({bool afresh = false}) async {
    if (state.busy) return;
    if (afresh) _reset();
    final library = ref.read(photoLibraryProvider);
    final finder = ref.read(finderRepositoryProvider);
    final days = state.window.days;
    if (!state.started && days != null) {
      _since = ref.read(clockProvider)().subtract(Duration(days: days));
    }
    final since = _since;
    final run = ++_run;
    state = state.copyWith(searching: true, started: true, failure: null);
    final total = await library.count(since);
    bool live() => ref.mounted && _run == run;
    if (!live()) return;
    state = state.copyWith(total: total);
    while (_cursor < total) {
      final length = math.min(_pageLength, total - _cursor);
      final page = await library.page(since, _cursor, length);
      if (!live()) return;
      if (page.isEmpty) break;
      final known = await finder.known([for (final photo in page) photo.id]);
      if (!live()) return;
      final Set<String> seen;
      switch (known) {
        case Ok(:final value):
          seen = value;
        case Err(:final failure):
          state = state.copyWith(searching: false, failure: failure);
          return;
      }
      for (final photo in page) {
        final found = seen.contains(photo.id)
            ? null
            : await _check(photo, library.reduced, finder.check);
        if (!live()) return;
        _cursor += 1;
        state = state.copyWith(
          checked: _cursor,
          skipped: state.skipped + (found == _Checked.skipped ? 1 : 0),
          results: found is FoundPhoto
              ? [...state.results, found]
              : state.results,
        );
      }
    }
    state = state.copyWith(searching: false, finished: true);
  }

  Future<Object?> _check(
    LibraryPhoto photo,
    Future<Uint8List?> Function(String id) reduced,
    Future<Result<PhotoOutline?, FinderFailure>> Function(Uint8List image)
    check,
  ) async {
    final image = await reduced(photo.id);
    if (image == null) return _Checked.skipped;
    return switch (await check(image)) {
      Ok(value: final outline?) => FoundPhoto(
        id: photo.id,
        takenAt: photo.takenAt,
        thumbnail: image,
        outline: outline,
      ),
      Ok() => null,
      Err() => _Checked.skipped,
    };
  }

  void toggle(String id) {
    if (state.importing) return;
    final selected = {...state.selected};
    if (!selected.remove(id)) selected.add(id);
    state = state.copyWith(selected: selected);
  }

  void setTogether({required bool together}) =>
      state = state.copyWith(together: together);

  void _drop(Set<String> ids) => state = state.copyWith(
    results: [
      for (final photo in state.results)
        if (!ids.contains(photo.id)) photo,
    ],
    selected: state.selected.difference(ids),
  );

  Future<void> dismiss() async {
    final ids = state.selected;
    if (ids.isEmpty || state.importing) return;
    final marked = await ref.read(finderRepositoryProvider).mark([
      ...ids,
    ], imported: false);
    if (!ref.mounted) return;
    switch (marked) {
      case Ok():
        _drop(ids);
      case Err(:final failure):
        state = state.copyWith(failure: failure);
    }
  }

  Future<void> import(TitleFor titleFor) async {
    if (state.busy || state.selected.isEmpty) return;
    final picked = state.picked..sort((a, b) => a.takenAt.compareTo(b.takenAt));
    state = state.copyWith(importing: true, importFailure: null, failure: null);
    final library = ref.read(photoLibraryProvider);
    final documents = ref.read(documentRepositoryProvider);
    final paths = <String, String>{};
    for (final photo in picked) {
      final path = await library.original(photo.id);
      if (path != null) paths[photo.id] = path;
    }
    final groups = state.together
        ? [paths.keys.toList()]
        : [
            for (final id in paths.keys) [id],
          ];
    var made = 0;
    for (final group in groups.where((group) => group.isNotEmpty)) {
      final result = await documents.createFromImages(
        folderId: folderId,
        title: titleFor(ref.read(clockProvider)(), group.length),
        imagePaths: [for (final id in group) ?paths[id]],
      );
      if (!ref.mounted) return;
      if (result case Err(:final failure)) {
        state = state.copyWith(importFailure: failure);
        break;
      }
      await ref.read(finderRepositoryProvider).mark(group, imported: true);
      if (!ref.mounted) return;
      made += 1;
      _drop(group.toSet());
    }
    ref.invalidate(folderDocumentsControllerProvider(folderId));
    unawaited(ref.read(textQueueProvider.notifier).resumePending());
    state = state.copyWith(
      importing: false,
      imported: state.imported + made,
      skipped: state.skipped + picked.length - paths.length,
    );
  }
}

enum _Checked { skipped }
