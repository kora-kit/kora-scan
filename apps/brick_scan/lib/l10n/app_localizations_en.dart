// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Brick Scan';

  @override
  String get vaultTitle => 'Folders';

  @override
  String get vaultEmptyTitle => 'No folders yet';

  @override
  String get vaultEmptyMessage =>
      'Folders keep your scans encrypted on this device.';

  @override
  String get vaultNewFolder => 'New folder';

  @override
  String get vaultFolderNameLabel => 'Folder name';

  @override
  String get vaultCreate => 'Create';

  @override
  String get vaultRetry => 'Try again';

  @override
  String get vaultFailureInvalidName =>
      'Use a name of 1 to 80 characters that is not already taken.';

  @override
  String get vaultFailureLocked =>
      'Your folders could not be unlocked on this device.';

  @override
  String get vaultFailureNewerData =>
      'This data was saved by a newer version of Brick Scan. Update the app to open it.';

  @override
  String vaultFailureUnexpected(String code) {
    return 'Something went wrong ($code).';
  }
}
