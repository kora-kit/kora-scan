import 'package:brick_scan/features/library/domain/library_preferences.dart';
import 'package:brick_scan/features/library/domain/library_view.dart';

class MemoryLibraryPreferences implements LibraryPreferences {
  new({
    this.view = const LibraryView(),
    this.welcome = true,
    this.autoRead = true,
  });

  LibraryView view;
  bool welcome;
  bool autoRead;

  @override
  Future<LibraryView> readView() async => view;

  @override
  Future<void> writeView(LibraryView view) async => this.view = view;

  @override
  Future<bool> welcomed() async => welcome;

  @override
  Future<void> markWelcomed() async => welcome = true;

  @override
  Future<bool> readsAutomatically() async => autoRead;

  @override
  Future<void> setReadsAutomatically({required bool on}) async => autoRead = on;
}
