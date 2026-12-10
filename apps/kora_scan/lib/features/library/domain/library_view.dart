import 'package:freezed_annotation/freezed_annotation.dart';

part 'library_view.freezed.dart';

enum LibraryOrder { changed, created, title }

enum LibraryLayout { list, grid }

@freezed
abstract class LibraryView with _$LibraryView {
  const factory({
    @Default(LibraryOrder.changed) LibraryOrder order,
    @Default(false) bool ascending,
    @Default(LibraryLayout.list) LibraryLayout layout,
    @Default(true) bool monthHeaders,
  }) = _LibraryView;

  const new _();

  bool get showsMonths => monthHeaders && order != LibraryOrder.title;
}
