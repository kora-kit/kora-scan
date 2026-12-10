const maxTitleCharacters = 80;

enum TitleProblem { empty, tooLong }

TitleProblem? titleProblem(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return TitleProblem.empty;
  if (trimmed.runes.length > maxTitleCharacters) return TitleProblem.tooLong;
  return null;
}
