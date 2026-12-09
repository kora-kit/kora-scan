import 'package:brick_scan/features/library/domain/library_preferences.dart';
import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StoredLibraryPreferences implements LibraryPreferences {
  const new();

  static const _orderKey = 'scan.library.order';
  static const _ascendingKey = 'scan.library.ascending';
  static const _layoutKey = 'scan.library.layout';
  static const _monthsKey = 'scan.library.months';
  static const _welcomedKey = 'scan.library.welcomed';
  static const _autoReadKey = 'scan.library.auto_read';

  @override
  Future<LibraryView> readView() => _read(const LibraryView(), (stored) {
    const fallback = LibraryView();
    return LibraryView(
      order:
          LibraryOrder.values.asNameMap()[stored.getString(_orderKey)] ??
          fallback.order,
      ascending: stored.getBool(_ascendingKey) ?? fallback.ascending,
      layout:
          LibraryLayout.values.asNameMap()[stored.getString(_layoutKey)] ??
          fallback.layout,
      monthHeaders: stored.getBool(_monthsKey) ?? fallback.monthHeaders,
    );
  });

  @override
  Future<void> writeView(LibraryView view) async {
    final stored = await SharedPreferences.getInstance();
    await stored.setString(_orderKey, view.order.name);
    await stored.setBool(_ascendingKey, view.ascending);
    await stored.setString(_layoutKey, view.layout.name);
    await stored.setBool(_monthsKey, view.monthHeaders);
  }

  @override
  Future<bool> welcomed() =>
      _read(true, (stored) => stored.getBool(_welcomedKey) ?? false);

  @override
  Future<void> markWelcomed() async {
    await (await SharedPreferences.getInstance()).setBool(_welcomedKey, true);
  }

  @override
  Future<bool> readsAutomatically() =>
      _read(true, (stored) => stored.getBool(_autoReadKey) ?? true);

  @override
  Future<void> setReadsAutomatically({required bool on}) async {
    await (await SharedPreferences.getInstance()).setBool(_autoReadKey, on);
  }

  Future<T> _read<T>(T fallback, T Function(SharedPreferences) read) async {
    try {
      return read(await SharedPreferences.getInstance());
    } on Exception {
      return fallback;
    }
  }
}
