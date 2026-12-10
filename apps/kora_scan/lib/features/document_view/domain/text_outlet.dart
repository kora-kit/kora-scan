abstract interface class TextOutlet {
  Future<void> copy(String text);

  Future<void> share(String text);
}
