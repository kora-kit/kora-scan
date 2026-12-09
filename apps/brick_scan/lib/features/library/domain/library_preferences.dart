import 'package:brick_scan/features/library/domain/library_view.dart';

abstract interface class LibraryPreferences {
  Future<LibraryView> readView();

  Future<void> writeView(LibraryView view);

  Future<bool> welcomed();

  Future<void> markWelcomed();

  Future<bool> readsAutomatically();

  Future<void> setReadsAutomatically({required bool on});
}
