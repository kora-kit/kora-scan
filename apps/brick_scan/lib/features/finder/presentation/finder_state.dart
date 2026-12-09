import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/finder/domain/finder_failure.dart';
import 'package:brick_scan/features/finder/domain/found_photo.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'finder_state.freezed.dart';

enum FinderStage { loading, intro, denied, ready }

@freezed
abstract class FinderState with _$FinderState {
  const factory({
    @Default(FinderStage.loading) FinderStage stage,
    @Default(PhotoAccess.denied) PhotoAccess access,
    @Default(FinderWindow.year) FinderWindow window,
    @Default(false) bool searching,
    @Default(false) bool started,
    @Default(false) bool finished,
    @Default(0) int checked,
    @Default(0) int total,
    @Default(0) int skipped,
    @Default(<FoundPhoto>[]) List<FoundPhoto> results,
    @Default(<String>{}) Set<String> selected,
    @Default(false) bool together,
    @Default(false) bool importing,
    @Default(0) int imported,
    FinderFailure? failure,
    DocumentFailure? importFailure,
  }) = _FinderState;

  const new _();

  bool get busy => searching || importing;

  List<FoundPhoto> get picked => [
    for (final photo in results)
      if (selected.contains(photo.id)) photo,
  ];
}
