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
  String get vaultRename => 'Rename';

  @override
  String get vaultRenameFolder => 'Rename folder';

  @override
  String get vaultSave => 'Save';

  @override
  String get vaultDelete => 'Delete';

  @override
  String get vaultDeleteFolderTitle => 'Delete this folder?';

  @override
  String vaultDeleteFolderMessage(String name) {
    return '“$name” will be removed from this device. This can’t be undone.';
  }

  @override
  String get vaultDeleteFolderConfirm => 'Delete folder';

  @override
  String get vaultKeepFolder => 'Keep folder';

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
  String get vaultFailureFolderNotFound => 'This folder no longer exists.';

  @override
  String vaultFailureUnexpected(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get vaultOpen => 'Open';

  @override
  String get vaultUnfiled => 'Unfiled scans';

  @override
  String get documentsEmptyTitle => 'No scans here yet';

  @override
  String get documentsEmptyMessage =>
      'Import photos of documents to keep them encrypted on this device.';

  @override
  String get documentsImport => 'Import images';

  @override
  String get documentsDefaultTitle => 'New scan';

  @override
  String documentsPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get documentTitleFallback => 'Scan';

  @override
  String get documentOptions => 'Options';

  @override
  String get documentRenameTitle => 'Rename scan';

  @override
  String get documentTitleLabel => 'Title';

  @override
  String get documentDelete => 'Delete scan';

  @override
  String get documentDeleteTitle => 'Delete this scan?';

  @override
  String documentDeleteMessage(String title) {
    return '“$title” and all its pages will be removed from this device. This can’t be undone.';
  }

  @override
  String get documentKeep => 'Keep scan';

  @override
  String pageLabel(int number) {
    return 'Page $number';
  }

  @override
  String pageLookAction(String look) {
    return 'Look: $look';
  }

  @override
  String get pageLookTitle => 'Choose a look';

  @override
  String get pageRotate => 'Rotate a quarter turn';

  @override
  String get pageMoveEarlier => 'Move earlier';

  @override
  String get pageMoveLater => 'Move later';

  @override
  String get pageDelete => 'Delete page';

  @override
  String get pageDeleteTitle => 'Delete this page?';

  @override
  String pageDeleteMessage(int number) {
    return 'Page $number will be removed from this device. This can’t be undone.';
  }

  @override
  String get pageKeep => 'Keep page';

  @override
  String get lookOriginal => 'Original';

  @override
  String get lookCleanColour => 'Clean colour';

  @override
  String get lookGreyscale => 'Greyscale';

  @override
  String get lookBlackWhite => 'Black and white';

  @override
  String get documentFailureNotFound => 'This scan no longer exists.';

  @override
  String get documentFailureFolderNotFound => 'This folder no longer exists.';

  @override
  String get documentFailurePageNotFound => 'This page no longer exists.';

  @override
  String get documentFailureInvalidTitle =>
      'Use a title of 1 to 80 characters.';

  @override
  String get documentFailureImageUnreadable =>
      'One of the images could not be read. Use JPEG or PNG photos.';

  @override
  String get documentFailureImageTooLarge =>
      'One of the images is too large to import.';

  @override
  String get documentFailureTooManyPages => 'A scan can hold up to 200 pages.';

  @override
  String get documentFailureLastPage =>
      'A scan needs at least one page. Delete the scan instead.';

  @override
  String documentFailureUnexpected(String code) {
    return 'Something went wrong ($code).';
  }
}
