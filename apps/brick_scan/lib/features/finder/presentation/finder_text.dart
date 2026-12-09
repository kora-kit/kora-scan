import 'package:brick_scan/features/finder/domain/finder_failure.dart';
import 'package:brick_scan/features/finder/domain/found_photo.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension FinderText on AppLocalizations {
  String finderFailure(FinderFailure failure) => switch (failure) {
    FinderPhotoUnreadable() => finderPhotoUnreadable,
    FinderUnexpected(:final code) => finderUnexpected(code),
  };

  String finderWindow(FinderWindow window) => switch (window) {
    FinderWindow.threeMonths => finderWindowThreeMonths,
    FinderWindow.year => finderWindowYear,
    FinderWindow.everything => finderWindowEverything,
  };
}
