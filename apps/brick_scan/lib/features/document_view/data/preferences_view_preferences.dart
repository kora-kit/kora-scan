import 'package:brick_scan/features/document_view/domain/page_columns.dart';
import 'package:brick_scan/features/document_view/domain/view_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesViewPreferences implements ViewPreferences {
  const new();

  static const _columns = 'scan.document.page_columns';
  static const _hidden = 'scan.document.hidden_suggestions';

  @override
  Future<int> pageColumns() async => clampPageColumns(
    (await SharedPreferences.getInstance()).getInt(_columns) ??
        defaultPageColumns,
  );

  @override
  Future<void> setPageColumns(int columns) async {
    await (await SharedPreferences.getInstance()).setInt(
      _columns,
      clampPageColumns(columns),
    );
  }

  @override
  Future<Set<String>> hiddenSuggestions() async =>
      ((await SharedPreferences.getInstance()).getStringList(_hidden) ?? [])
          .toSet();

  @override
  Future<void> hideSuggestions(String documentId) async {
    final preferences = await SharedPreferences.getInstance();
    final hidden = {...?preferences.getStringList(_hidden), documentId};
    await preferences.setStringList(_hidden, hidden.toList());
  }
}

class MemoryViewPreferences implements ViewPreferences {
  new({this.columns = defaultPageColumns});

  int columns;
  final Set<String> hidden = {};

  @override
  Future<int> pageColumns() async => columns;

  @override
  Future<void> setPageColumns(int columns) async =>
      this.columns = clampPageColumns(columns);

  @override
  Future<Set<String>> hiddenSuggestions() async => {...hidden};

  @override
  Future<void> hideSuggestions(String documentId) async =>
      hidden.add(documentId);
}
