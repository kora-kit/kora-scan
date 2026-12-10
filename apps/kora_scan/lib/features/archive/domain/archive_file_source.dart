abstract interface class ArchiveFileSource {
  Future<String?> pickArchive();

  Future<void> discardPicked();
}
