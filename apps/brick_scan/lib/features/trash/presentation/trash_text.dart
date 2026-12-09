import 'package:brick_scan/features/library/presentation/library_banners.dart';
import 'package:brick_scan/features/trash/domain/trash_failure.dart';
import 'package:brick_scan/features/trash/presentation/trash_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension TrashText on AppLocalizations {
  String trashFailure(TrashFailure failure) => switch (failure) {
    TrashNotFound() => trashFailureNotFound,
    TrashUnexpected(:final code) => trashFailureUnexpected(code),
  };

  String trashNotice(TrashNotice notice) => switch (notice) {
    TrashRestoredUnfiled(:final title) => trashRestoredUnfiled(title),
    TrashActionFailed(:final failure) => trashFailure(failure),
    TrashRestoredMany(:final count, toNoFolder: true) =>
      libraryTrashRestoredNoFolder(count),
    TrashRestoredMany(:final count) => libraryTrashRestored(count),
    TrashManyFailed(:final failure) => libraryFailure(failure),
  };
}
