import 'package:brick_scan/features/document_view/data/document_view_providers.dart';
import 'package:brick_scan/features/document_view/domain/page_columns.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'view_settings.g.dart';

@Riverpod(keepAlive: true)
class PageColumns extends _$PageColumns {
  @override
  Future<int> build() => ref.watch(viewPreferencesProvider).pageColumns();

  Future<void> change(int by) async {
    final next = clampPageColumns((state.value ?? defaultPageColumns) + by);
    state = AsyncData(next);
    await ref.read(viewPreferencesProvider).setPageColumns(next);
  }
}

@Riverpod(keepAlive: true)
class HiddenSuggestions extends _$HiddenSuggestions {
  @override
  Future<Set<String>> build() =>
      ref.watch(viewPreferencesProvider).hiddenSuggestions();

  Future<void> hide(String documentId) async {
    state = AsyncData({...?state.value, documentId});
    await ref.read(viewPreferencesProvider).hideSuggestions(documentId);
  }
}
