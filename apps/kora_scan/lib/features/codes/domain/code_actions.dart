abstract interface class CodeActions {
  Future<void> copy(String text);

  Future<void> share(String text);

  Future<bool> openWebAddress(String address);
}
