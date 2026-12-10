enum TextFileKind { plain, markdown }

const plainTextExtensions = ['txt', 'text'];
const markdownExtensions = ['md', 'markdown'];
const List<String> textFileExtensions = [
  ...plainTextExtensions,
  ...markdownExtensions,
];

String? fileExtension(String path) {
  final name = path.substring(path.lastIndexOf(RegExp(r'[/\\]')) + 1);
  final dot = name.lastIndexOf('.');
  if (dot < 0 || dot == name.length - 1) return null;
  return name.substring(dot + 1).toLowerCase();
}

TextFileKind? textFileKind(String path) {
  final extension = fileExtension(path);
  if (plainTextExtensions.contains(extension)) return TextFileKind.plain;
  if (markdownExtensions.contains(extension)) return TextFileKind.markdown;
  return null;
}
