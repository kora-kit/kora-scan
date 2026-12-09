abstract interface class ViewPreferences {
  Future<int> pageColumns();

  Future<void> setPageColumns(int columns);

  Future<Set<String>> hiddenSuggestions();

  Future<void> hideSuggestions(String documentId);
}
