sealed class PageCode {
  const new();
}

final class ReadableCode extends PageCode {
  const new({required this.text, required this.webAddress});

  final String text;
  final bool webAddress;
}

final class UnreadableCode extends PageCode {
  const new();
}
