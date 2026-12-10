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
  String get libraryTitle => 'Library';

  @override
  String get librarySearchHint => 'Search documents and their text';

  @override
  String librarySearchIn(String name) {
    return 'Search in $name';
  }

  @override
  String librarySortButton(String order) {
    return 'Sort and view, currently $order';
  }

  @override
  String get libraryMoreOptions => 'More options';

  @override
  String get librarySelectDocuments => 'Select documents';

  @override
  String get libraryRecentlyDeleted => 'Recently deleted';

  @override
  String libraryRecentlyDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recently deleted, $count',
      zero: 'Recently deleted',
    );
    return '$_temp0';
  }

  @override
  String get librarySettings => 'Settings';

  @override
  String get libraryAll => 'All';

  @override
  String get libraryNoFolder => 'No folder';

  @override
  String get libraryNewFolder => 'New folder';

  @override
  String libraryDocumentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
      zero: 'No documents',
    );
    return '$_temp0';
  }

  @override
  String get libraryFolderOptions => 'Folder options';

  @override
  String get libraryRenameFolder => 'Rename folder';

  @override
  String get libraryDeleteFolder => 'Delete folder';

  @override
  String get libraryScan => 'Scan';

  @override
  String libraryScanInto(String name) {
    return 'Scan into $name';
  }

  @override
  String get libraryImport => 'Import';

  @override
  String libraryImportInto(String name) {
    return 'Import into $name';
  }

  @override
  String get libraryEmptyTitle => 'No documents yet';

  @override
  String get libraryEmptyMessage =>
      'Scan a page or import pictures and PDFs. Everything stays encrypted on this phone.';

  @override
  String get libraryFolderEmptyTitle => 'This folder is empty';

  @override
  String get libraryFolderEmptyMessage => 'Scan or import straight into it.';

  @override
  String get libraryNoFolderEmptyTitle => 'Every document is in a folder';

  @override
  String libraryPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String libraryChanged(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String libraryRowLabel(String title, String pages, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$title, $pages, changed $dateString';
  }

  @override
  String libraryMonth(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.yMMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$monthString';
  }

  @override
  String get libraryNewMark => 'New';

  @override
  String libraryMoreFor(String title) {
    return 'More actions for $title';
  }

  @override
  String get libraryThumbnailMissing => 'No preview';

  @override
  String get libraryLoading => 'Opening your library';

  @override
  String get libraryOpen => 'Open';

  @override
  String get libraryShareExport => 'Share or export';

  @override
  String get librarySign => 'Sign';

  @override
  String get libraryMerge => 'Merge with others';

  @override
  String get librarySplit => 'Split';

  @override
  String get librarySplitNeedsPages => 'Needs more than one page';

  @override
  String get libraryRedact => 'Black out text';

  @override
  String get libraryStamps => 'Stamps';

  @override
  String get libraryWatermark => 'Watermark';

  @override
  String get libraryPrint => 'Print';

  @override
  String get libraryRename => 'Rename';

  @override
  String get libraryMove => 'Move to folder';

  @override
  String get librarySelect => 'Select';

  @override
  String get libraryDelete => 'Delete';

  @override
  String get libraryGroupShare => 'Share and sign';

  @override
  String get libraryGroupPdf => 'PDF tools';

  @override
  String get libraryGroupDocument => 'Document';

  @override
  String libraryMenuSummary(String pages, String folder) {
    return '$pages · $folder';
  }

  @override
  String get libraryCancelSelection => 'Cancel selection';

  @override
  String librarySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
      zero: 'Choose documents',
    );
    return '$_temp0';
  }

  @override
  String librarySelectedHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected in other folders',
      one: '1 selected in other folders',
    );
    return '$_temp0';
  }

  @override
  String get librarySelectAll => 'Select all';

  @override
  String get librarySelectNone => 'Select none';

  @override
  String libraryMoveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count documents',
      one: 'Move 1 document',
    );
    return '$_temp0';
  }

  @override
  String libraryMergeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Merge $count documents',
      one: 'Merge 1 document',
    );
    return '$_temp0';
  }

  @override
  String libraryShareCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Share $count documents',
      one: 'Share 1 document',
    );
    return '$_temp0';
  }

  @override
  String libraryDeleteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count documents',
      one: 'Delete 1 document',
    );
    return '$_temp0';
  }

  @override
  String get libraryMergeNeedsTwo => 'Choose at least two documents to merge.';

  @override
  String get libraryActionMove => 'Move';

  @override
  String get libraryActionMerge => 'Merge';

  @override
  String get libraryActionShare => 'Share';

  @override
  String get libraryActionDelete => 'Delete';

  @override
  String get libraryActionMore => 'More';

  @override
  String librarySelected(String title) {
    return '$title, selected';
  }

  @override
  String libraryNotSelected(String title) {
    return '$title, not selected';
  }

  @override
  String get librarySortTitle => 'Sort and view';

  @override
  String get libraryOrderGroup => 'Order';

  @override
  String get libraryViewGroup => 'View';

  @override
  String get libraryOrderChanged => 'Date changed';

  @override
  String get libraryOrderCreated => 'Date created';

  @override
  String get libraryOrderTitle => 'Title';

  @override
  String get libraryNewestFirst => 'Newest first';

  @override
  String get libraryOldestFirst => 'Oldest first';

  @override
  String get libraryAToZ => 'A to Z';

  @override
  String get libraryZToA => 'Z to A';

  @override
  String get libraryList => 'List';

  @override
  String get libraryGrid => 'Grid';

  @override
  String get libraryMonthHeaders => 'Group by month';

  @override
  String get libraryMonthHeadersHint => 'Only while ordering by date';

  @override
  String get libraryFolderName => 'Folder name';

  @override
  String get libraryCreateFolder => 'Create folder';

  @override
  String get librarySaveName => 'Save name';

  @override
  String get libraryCancel => 'Cancel';

  @override
  String get libraryNameEmpty => 'Type a name for the folder.';

  @override
  String libraryNameTooLong(int max) {
    return 'Use at most $max characters.';
  }

  @override
  String get libraryNameTaken => 'A folder with this name already exists.';

  @override
  String libraryFolderCreated(String name) {
    return 'Folder $name created';
  }

  @override
  String libraryFolderRenamed(String name) {
    return 'Folder renamed to $name';
  }

  @override
  String libraryMoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count documents',
      one: 'Move 1 document',
    );
    return '$_temp0';
  }

  @override
  String get libraryCurrentFolder => 'Current folder';

  @override
  String get libraryMoveNewFolder => 'Move into a new folder';

  @override
  String libraryMoved(int count, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents moved to $folder',
      one: 'Moved to $folder',
    );
    return '$_temp0';
  }

  @override
  String libraryDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents moved to Recently deleted',
      one: 'Moved to Recently deleted',
    );
    return '$_temp0';
  }

  @override
  String get libraryUndo => 'Undo';

  @override
  String get libraryUndone => 'Put back as it was';

  @override
  String get libraryUndoMove => 'Undo move';

  @override
  String get libraryUndoDelete => 'Undo delete';

  @override
  String get libraryFailureDocumentMissing =>
      'A document is no longer here, so nothing was changed.';

  @override
  String get libraryFailureFolderMissing =>
      'That folder no longer exists, so nothing was moved.';

  @override
  String libraryFailureUnexpected(String code) {
    return 'Something went wrong ($code). Nothing was changed.';
  }

  @override
  String libraryDeleteOneTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String libraryDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count documents?',
      one: 'Delete 1 document?',
    );
    return '$_temp0';
  }

  @override
  String libraryDeleteMessage(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'They move to Recently deleted for $days days.',
      one: 'It moves to Recently deleted for $days days.',
    );
    return '$_temp0';
  }

  @override
  String get libraryDeleteConfirm => 'Delete';

  @override
  String libraryDeleteFolderTitle(String name) {
    return 'Delete the folder $name?';
  }

  @override
  String get libraryDeleteFolderEmpty =>
      'The folder is empty. No document is touched.';

  @override
  String libraryDeleteFolderHolds(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The folder $name holds $count documents.',
      one: 'The folder $name holds 1 document.',
    );
    return '$_temp0';
  }

  @override
  String get libraryDeleteFolderMoveOut => 'Move documents to No folder';

  @override
  String get libraryDeleteFolderWithDocuments => 'Delete with its documents';

  @override
  String libraryFolderDeleted(String name) {
    return 'Folder $name deleted';
  }

  @override
  String libraryReading(int done, int total) {
    return 'Reading text, $done of $total pages';
  }

  @override
  String libraryUnfinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'An unfinished scan has $count pages',
      one: 'An unfinished scan has 1 page',
    );
    return '$_temp0';
  }

  @override
  String get libraryUnfinishedReview => 'Review';

  @override
  String get libraryCannotOpenTitle => 'Your library cannot be opened';

  @override
  String get libraryCannotOpenKey =>
      'Your documents cannot be unlocked on this phone right now. Nothing has been deleted. Restarting the phone may help.';

  @override
  String get libraryCannotOpenNewer =>
      'Your documents were saved by a newer version of Brick Scan. Update the app to open them. Nothing was changed.';

  @override
  String get libraryCannotOpenDamaged =>
      'The stored documents cannot be read. Nothing was deleted. Updating the app may help.';

  @override
  String get libraryTryAgain => 'Try again';

  @override
  String get libraryWelcomeTitle => 'Brick Scan';

  @override
  String get libraryWelcomeLead =>
      'Scan paper into clean documents you can search, sign and share.';

  @override
  String get libraryWelcomeOffline => 'Works without the internet';

  @override
  String get libraryWelcomeOfflineDetail =>
      'Nothing you scan is ever sent anywhere.';

  @override
  String get libraryWelcomeEncrypted => 'Encrypted on this phone';

  @override
  String get libraryWelcomeEncryptedDetail =>
      'Your documents are locked away in the app’s own storage.';

  @override
  String get libraryWelcomeFree => 'No account and no adverts';

  @override
  String get libraryWelcomeFreeDetail =>
      'Every tool is free. There is nothing to sign up for.';

  @override
  String get libraryWelcomeStart => 'Start using the app';

  @override
  String get libraryWelcomePrivacy => 'Read how your data is handled';

  @override
  String libraryDetailPair(String first, String second) {
    return '$first · $second';
  }

  @override
  String get libraryPrivacyTitle => 'Privacy';

  @override
  String get libraryPrivacyLead =>
      'Brick Scan keeps your documents to itself. Here is exactly what it does and does not do.';

  @override
  String get libraryPrivacyNoNetwork => 'No internet';

  @override
  String get libraryPrivacyNoNetworkDetail =>
      'The app never connects to the internet. Nothing you scan, type or read is sent anywhere.';

  @override
  String get libraryPrivacyNoAccount => 'No account, no tracking, no adverts';

  @override
  String get libraryPrivacyNoAccountDetail =>
      'There is no sign-in, no analytics, no crash upload and no advertising.';

  @override
  String get libraryPrivacyEncrypted => 'Encrypted on this phone';

  @override
  String get libraryPrivacyEncryptedDetail =>
      'Documents, pages and recognised text are stored encrypted. The key stays in this phone’s secure storage.';

  @override
  String get libraryPrivacyExport => 'Only what you share leaves';

  @override
  String get libraryPrivacyExportDetail =>
      'A document leaves the app only when you share, export or print it. The data archive you export is not encrypted.';

  @override
  String get libraryPrivacyLock => 'The app lock';

  @override
  String get libraryPrivacyLockDetail =>
      'The app lock hides your library behind your device’s own screen lock. It does not change how documents are encrypted.';

  @override
  String get libraryLicences => 'Licences';

  @override
  String get libraryLicencesDetail => 'Open-source components used by the app';

  @override
  String get libraryAbout => 'About';

  @override
  String get librarySettingsSecurity => 'Security';

  @override
  String get librarySettingsText => 'Text recognition';

  @override
  String get librarySettingsData => 'Your data';

  @override
  String get librarySettingsFinder => 'Finding photos';

  @override
  String get libraryReadAutomatically => 'Read text automatically';

  @override
  String get libraryReadAutomaticallyOn =>
      'New pages are read in the background so you can search them.';

  @override
  String get libraryReadAutomaticallyOff =>
      'Text is read only when you ask for it on a document.';

  @override
  String libraryRecentlyDeletedDetail(int days) {
    return 'Deleted documents are kept for $days days';
  }

  @override
  String get libraryPrivacyOpen => 'How Brick Scan handles your data';

  @override
  String libraryTrashLead(int days) {
    return 'Documents stay here for $days days, then they are removed for good.';
  }

  @override
  String libraryTrashRestoreSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restore $count',
      one: 'Restore',
    );
    return '$_temp0';
  }

  @override
  String libraryTrashRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents restored',
      one: 'Document restored',
    );
    return '$_temp0';
  }

  @override
  String libraryTrashRestoredNoFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restored, some to No folder because their folder is gone',
      one: 'Restored to No folder because its folder is gone',
    );
    return '$_temp0';
  }

  @override
  String get libraryTrashSelect => 'Select';

  @override
  String get libraryTrashItems => 'Documents';

  @override
  String get libraryTrashSoonest => 'Next removal';

  @override
  String libraryTrashSoonestDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'Today',
    );
    return '$_temp0';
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
  String get documentsImport => 'Import';

  @override
  String documentDefaultTitle(DateTime date, DateTime time, String pages) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.jm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Scan $dateString $timeString, $pages';
  }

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
  String documentDeleteMessage(String title, int days) {
    return '“$title” moves to Recently deleted. You can restore it there for $days days.';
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
  String pageSizeAction(String size) {
    return 'Page size: $size';
  }

  @override
  String get pageSizeTitle => 'Choose a page size';

  @override
  String get pageSizeScopeTitle => 'Use this size for';

  @override
  String get pageSizeThisPage => 'This page';

  @override
  String get pageSizeEveryPage => 'Every page';

  @override
  String get pageSizeAutomatic => 'Automatic';

  @override
  String get pageSizeA4 => 'A4';

  @override
  String get pageSizeLetter => 'US Letter';

  @override
  String get pageSizeIdCard => 'ID card';

  @override
  String get pageSizePassport => 'Passport page';

  @override
  String get facingSplitAction => 'Split facing pages';

  @override
  String get facingSplitTitle => 'Split facing pages';

  @override
  String get facingSplitConfirm => 'Split into two pages';

  @override
  String get facingSplitLine => 'Split line';

  @override
  String facingSplitPosition(int percent) {
    return '$percent% from the left';
  }

  @override
  String get facingSplitLeftFirst => 'Left page first';

  @override
  String get facingSplitRightFirst => 'Right page first';

  @override
  String get facingSplitLoading => 'Loading the page';

  @override
  String get facingSplitNoPreview => 'The page could not be shown';

  @override
  String get codesAction => 'Find codes';

  @override
  String get codesTitle => 'Codes on this page';

  @override
  String get codesLooking => 'Looking for codes';

  @override
  String get codesNone => 'No codes found';

  @override
  String get codesNoneMessage => 'No QR code could be found on this page.';

  @override
  String get codesUnreadable => 'A code was found but could not be read';

  @override
  String get codesWebAddress => 'Web address';

  @override
  String get codesText => 'Text';

  @override
  String get codesCopy => 'Copy';

  @override
  String get codesShare => 'Share';

  @override
  String get codesOpen => 'Open in browser';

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
  String get lookShadowFree => 'Shadow-free';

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
      'One of the images could not be read. JPEG, PNG, WebP, GIF, BMP and TIFF pictures work. If it is a HEIC photo this phone cannot open, save it as JPEG and bring it in again.';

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

  @override
  String get documentFailureInvalidCorners =>
      'These corners can’t be used for this page.';

  @override
  String get pageAdjustCorners => 'Adjust corners';

  @override
  String get pageAdjustFrontCorners => 'Adjust front corners';

  @override
  String get pageAdjustBackCorners => 'Adjust back corners';

  @override
  String get cornerConfirm => 'Use these corners';

  @override
  String get cornerResetDetected => 'Reset to detected edges';

  @override
  String get cornerWholeImage => 'Use the whole picture';

  @override
  String get cornerTopLeft => 'Top left corner';

  @override
  String get cornerTopRight => 'Top right corner';

  @override
  String get cornerBottomRight => 'Bottom right corner';

  @override
  String get cornerBottomLeft => 'Bottom left corner';

  @override
  String get edgeTop => 'Top edge';

  @override
  String get edgeRight => 'Right edge';

  @override
  String get edgeBottom => 'Bottom edge';

  @override
  String get edgeLeft => 'Left edge';

  @override
  String cornerPosition(int across, int down) {
    return '$across% across, $down% down';
  }

  @override
  String get cornerMoveLeft => 'Move left';

  @override
  String get cornerMoveRight => 'Move right';

  @override
  String get cornerMoveUp => 'Move up';

  @override
  String get cornerMoveDown => 'Move down';

  @override
  String get cornerMoveFarLeft => 'Move far left';

  @override
  String get cornerMoveFarRight => 'Move far right';

  @override
  String get cornerMoveFarUp => 'Move far up';

  @override
  String get cornerMoveFarDown => 'Move far down';

  @override
  String get cornerProblemOutside => 'A corner is outside the picture.';

  @override
  String get cornerProblemNotConvex =>
      'The corners cross over. Place them in order around the page.';

  @override
  String get cornerProblemTooSmall =>
      'The corners enclose too little of the picture.';

  @override
  String get captureScan => 'Scan with camera';

  @override
  String get captureScreenTitle => 'Scan pages';

  @override
  String get captureIntroTitle => 'Use the camera to scan';

  @override
  String get captureIntroMessage =>
      'Brick Scan uses the camera to photograph your pages. Pictures are stored encrypted on this device and are never uploaded. You can import images instead.';

  @override
  String get captureIntroContinue => 'Continue to camera';

  @override
  String get captureImportInstead => 'Import images instead';

  @override
  String get captureDeniedTitle => 'The camera is off for Brick Scan';

  @override
  String get captureDeniedMessage =>
      'Turn on camera access for Brick Scan in your device settings, or import images instead.';

  @override
  String get captureUnavailableTitle => 'The camera can’t be used right now';

  @override
  String get captureUnavailableMessage =>
      'No camera could be opened. You can import images instead.';

  @override
  String get captureCardFront => 'Take the front';

  @override
  String get captureCardBack => 'Take the back';

  @override
  String get captureCardSkipBack => 'Skip the back';

  @override
  String get outlineNone => 'No page in view';

  @override
  String get outlineFound => 'Page found';

  @override
  String get outlineSteady => 'Page steady';

  @override
  String get captureShutter => 'Take picture';

  @override
  String captureRetakeShutter(int number) {
    return 'Retake page $number';
  }

  @override
  String get captureFull =>
      'A scan can hold up to 200 pages. Finish this scan to keep going.';

  @override
  String get captureRetake => 'Retake';

  @override
  String get captureLeaveTitle => 'Keep the pages you took?';

  @override
  String get captureKeepAsScan => 'Keep as a scan';

  @override
  String get captureDiscardPages => 'Discard pages';

  @override
  String get captureStay => 'Keep scanning';

  @override
  String get captureFailureUnreadable =>
      'The picture could not be read. Try again.';

  @override
  String get captureFailureTooLarge => 'The picture is too large to keep.';

  @override
  String get captureFailureCameraStopped => 'The camera stopped. Try again.';

  @override
  String get captureFailureNotFound => 'This page is no longer available.';

  @override
  String captureFailureUnexpected(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get captureOpening => 'Opening the camera';

  @override
  String captureUnfinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return 'You have an unfinished scan with $_temp0.';
  }

  @override
  String get captureReview => 'Review';

  @override
  String get exportPaperA4 => 'A4';

  @override
  String get exportPaperLetter => 'US Letter';

  @override
  String get exportPaperFit => 'Fit to page';

  @override
  String get exportPreparing => 'Preparing the PDF';

  @override
  String exportPagesDone(int done, int total) {
    return '$done of $total pages';
  }

  @override
  String get exportCancel => 'Stop';

  @override
  String get exportSizeLimit => 'Size limit in MB (optional)';

  @override
  String get exportSizeLimitHint => 'For example 2';

  @override
  String get exportSizeLimitUnreadable =>
      'Type a number of megabytes, or leave this empty.';

  @override
  String get exportSizeLimitTooSmall => 'The smallest limit is 0.05 MB.';

  @override
  String get exportOverTargetTitle => 'Over the size limit';

  @override
  String exportOverTargetMessage(double limit, double size) {
    final intl.NumberFormat limitNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 2,
        );
    final String limitString = limitNumberFormat.format(limit);
    final intl.NumberFormat sizeNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 2,
        );
    final String sizeString = sizeNumberFormat.format(size);

    return 'The PDF could not be made smaller than $limitString MB and still be readable. The smallest file is $sizeString MB. Share it anyway?';
  }

  @override
  String get exportOverTargetShare => 'Share it';

  @override
  String get exportOverTargetCancel => 'Don\'t share';

  @override
  String get exportFailureTargetTooSmall =>
      'That size limit is too small for any readable PDF.';

  @override
  String get exportPasswordProtect => 'Protect with a password';

  @override
  String get exportPasswordOff => 'Off';

  @override
  String get exportPasswordOn => 'Readers will ask for the password';

  @override
  String get exportPasswordWarning =>
      'A forgotten password cannot be recovered, by you or by Brick Scan. Keep it somewhere safe.';

  @override
  String get exportPassword => 'Password';

  @override
  String get exportPasswordRepeat => 'Type the password again';

  @override
  String get exportPasswordMismatch => 'The two passwords are not the same.';

  @override
  String get exportPasswordTooLong => 'This password is too long.';

  @override
  String get exportFailureBadPassword =>
      'The password could not be used. Try a different one.';

  @override
  String get exportWatermark => 'Watermark text (optional)';

  @override
  String get exportWatermarkHint => 'For example who this copy is for';

  @override
  String get exportWatermarkTooLong => 'Keep the watermark to 60 characters.';

  @override
  String get exportFailureWatermarkText =>
      'The watermark has a character that cannot be drawn yet. Latin, Greek and Cyrillic letters work.';

  @override
  String get exportFailureCancelled => 'The export was stopped.';

  @override
  String get exportFailureBusy => 'This document is already being exported.';

  @override
  String get exportFailureMissing => 'This document no longer exists.';

  @override
  String get exportFailureUnreadable =>
      'A page could not be read, so nothing was exported.';

  @override
  String get exportFailureNotWritten =>
      'The PDF could not be saved. Check that there is free space and try again.';

  @override
  String exportFailureUnexpected(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get exportMenu => 'Export';

  @override
  String get exportTitle => 'Export';

  @override
  String get exportAction => 'Export and share';

  @override
  String get exportKindPdf => 'PDF';

  @override
  String get exportKindImages => 'Images';

  @override
  String get exportFormatJpeg => 'JPEG';

  @override
  String get exportFormatPng => 'PNG';

  @override
  String get mergeMenu => 'Merge with other scans';

  @override
  String get splitMenu => 'Split into separate scans';

  @override
  String get mergeTitle => 'Merge scans';

  @override
  String mergeDefaultTitle(String title) {
    return '$title (merged)';
  }

  @override
  String get mergeAction => 'Merge';

  @override
  String mergeOrder(int position) {
    return 'Position $position in the merged scan';
  }

  @override
  String get mergeNothingTitle => 'No other scans here';

  @override
  String get mergeNothingMessage =>
      'Merging works with scans in the same folder. Move a scan here first.';

  @override
  String get splitTitle => 'Split scan';

  @override
  String get splitRangesLabel => 'Pages for each new scan';

  @override
  String splitRangesHint(int count) {
    return 'For example 1-2, 3-$count';
  }

  @override
  String get splitAction => 'Split';

  @override
  String splitPartTitle(String title, int number) {
    return '$title ($number)';
  }

  @override
  String get combineWorking => 'Copying pages';

  @override
  String get combineCancelled => 'Stopped. Nothing was created.';

  @override
  String get combineDocumentMissing => 'One of these scans no longer exists.';

  @override
  String get combinePageUnreadable =>
      'A page could not be read, so nothing was created.';

  @override
  String get combineTooManyPages => 'A scan can hold up to 200 pages.';

  @override
  String get combineInvalidRange =>
      'Use page numbers and ranges such as 1-3, 5 within this scan.';

  @override
  String get combineInvalidTitle =>
      'Titles must be between 1 and 80 characters.';

  @override
  String combineUnexpected(String code) {
    return 'Something went wrong ($code). Nothing was created.';
  }

  @override
  String get printMenu => 'Print';

  @override
  String get printTitle => 'Print';

  @override
  String get printPreparing => 'Getting the pages ready to print';

  @override
  String get printPageUnreadable =>
      'A page could not be read, so nothing was sent to print.';

  @override
  String get printNotPrepared =>
      'The pages could not be prepared. Check that there is free space and try again.';

  @override
  String get printUnavailable => 'Printing is not available on this device.';

  @override
  String get printClose => 'Close';

  @override
  String get redactMenu => 'Redact';

  @override
  String get redactTitle => 'Redact';

  @override
  String get redactWorking => 'Making the redacted copy';

  @override
  String get redactNotice =>
      'Drag over what you want to hide. The new copy is solid black there and nothing under it can be recovered.';

  @override
  String redactedTitle(String title) {
    return '$title (redacted)';
  }

  @override
  String get redactAdd => 'Add box';

  @override
  String get redactRemove => 'Remove box';

  @override
  String get redactSave => 'Save redacted copy';

  @override
  String get redactBoxLabel => 'Hidden area';

  @override
  String get redactPageLabel => 'Page. Drag to hide an area.';

  @override
  String get redactWider => 'Make wider';

  @override
  String get redactNarrower => 'Make narrower';

  @override
  String get redactTaller => 'Make taller';

  @override
  String get redactShorter => 'Make shorter';

  @override
  String get redactNothingBoxed => 'Mark at least one area to hide.';

  @override
  String get redactBoxOutOfPage => 'Keep every box inside the page.';

  @override
  String get redactBoxTooSmall =>
      'A box is too small. Make it larger or remove it.';

  @override
  String get redactDoneTitle => 'Redacted copy saved';

  @override
  String redactDoneMessage(int days) {
    return 'The original still shows everything you hid. Delete the original? It stays in Recently deleted for $days days.';
  }

  @override
  String get redactDeleteSource => 'Delete the original';

  @override
  String get redactKeepSource => 'Keep both';

  @override
  String get signMenu => 'Sign';

  @override
  String get signTitle => 'Sign';

  @override
  String get signLoading => 'Loading the page';

  @override
  String get signWorking => 'Making the signed copy';

  @override
  String get signDrawnNotice =>
      'This adds a drawing of your signature to a new copy. It is not a certified digital signature.';

  @override
  String signedTitle(String title) {
    return '$title (signed)';
  }

  @override
  String signPageOf(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get signPreviousPage => 'Previous page';

  @override
  String get signNextPage => 'Next page';

  @override
  String get signAdd => 'Add signature';

  @override
  String get signSave => 'Save signed copy';

  @override
  String get signMoveLeft => 'Move left';

  @override
  String get signMoveRight => 'Move right';

  @override
  String get signMoveUp => 'Move up';

  @override
  String get signMoveDown => 'Move down';

  @override
  String get signLarger => 'Make larger';

  @override
  String get signSmaller => 'Make smaller';

  @override
  String get signaturePickTitle => 'Choose a signature';

  @override
  String get signatureSavedHint =>
      'Tap a signature to use it. Press and hold to delete it.';

  @override
  String get signatureSavedLabel => 'Saved signature';

  @override
  String get signatureDraw => 'Draw a new signature';

  @override
  String get signatureDeleteTitle => 'Delete this signature?';

  @override
  String get signatureDeleteMessage =>
      'It will no longer be offered. Copies you already signed keep it.';

  @override
  String get signatureDelete => 'Delete';

  @override
  String get signaturePadLabel => 'Signature drawing area';

  @override
  String get signaturePadClear => 'Clear';

  @override
  String get signaturePadBaseline => 'Sign above the line';

  @override
  String get signaturePadCancel => 'Cancel';

  @override
  String get signaturePadUndo => 'Undo last stroke';

  @override
  String get signaturePadKeep => 'Save';

  @override
  String get signaturePadOnce => 'Use once';

  @override
  String get signaturePadWeightFine => 'Fine';

  @override
  String get signaturePadWeightMedium => 'Medium';

  @override
  String get signaturePadWeightBold => 'Bold';

  @override
  String get signatureInkBlack => 'Black';

  @override
  String get signatureInkBlue => 'Blue';

  @override
  String get signatureFromPhoto => 'From a photo';

  @override
  String get signaturePhotoSourceTitle => 'Signature from a photo';

  @override
  String get signaturePhotoSourceMessage =>
      'Sign on plain paper with a dark pen. The paper is removed and only the ink is kept.';

  @override
  String get signaturePhotoTake => 'Take a photo';

  @override
  String get signaturePhotoChoose => 'Choose an image';

  @override
  String get signaturePhotoTitle => 'Signature from a photo';

  @override
  String get signaturePhotoIntroTitle => 'Photograph your signature';

  @override
  String get signaturePhotoIntroMessage =>
      'The camera is used only to take this picture. It stays on this device.';

  @override
  String get signaturePhotoIntroContinue => 'Open the camera';

  @override
  String get signaturePhotoOpening => 'Opening the camera';

  @override
  String get signaturePhotoDeniedTitle => 'The camera is not allowed';

  @override
  String get signaturePhotoDeniedMessage =>
      'Allow the camera in the system settings, or choose an image you already have.';

  @override
  String get signaturePhotoUnavailableTitle => 'No camera to use';

  @override
  String get signaturePhotoUnavailableMessage =>
      'Choose an image you already have instead.';

  @override
  String get signaturePhotoTryAgain => 'Try again';

  @override
  String get signaturePhotoAim => 'Fill the frame with your signature';

  @override
  String get signaturePhotoShutter => 'Take the photo';

  @override
  String get signaturePhotoShotFailed =>
      'The photo could not be taken. Try again.';

  @override
  String get signaturePhotoNothingChosen => 'No image was chosen.';

  @override
  String get signaturePhotoLifting => 'Finding your signature';

  @override
  String get signaturePhotoPreview => 'Your signature without the paper';

  @override
  String get signaturePhotoStrength => 'Strength';

  @override
  String get signaturePhotoStrengthLabel => 'How much faint ink is kept';

  @override
  String signaturePhotoStrengthValue(int percent) {
    return '$percent percent';
  }

  @override
  String get signaturePhotoCropHint => 'Drag an edge inwards to trim it.';

  @override
  String get signaturePhotoCropLeft => 'Trim the left edge';

  @override
  String get signaturePhotoCropTop => 'Trim the top edge';

  @override
  String get signaturePhotoCropRight => 'Trim the right edge';

  @override
  String get signaturePhotoCropBottom => 'Trim the bottom edge';

  @override
  String get signaturePhotoCropReset => 'Undo trimming';

  @override
  String get signaturePhotoRetake => 'Retake';

  @override
  String get signaturePhotoChooseAnother => 'Choose another';

  @override
  String get signaturePhotoSave => 'Save signature';

  @override
  String get signNoInk =>
      'No pen strokes were found. Use a darker pen on plain paper, move closer, or raise the strength.';

  @override
  String get signPhotoUnreadable =>
      'This image could not be read. JPEG, PNG, WebP, GIF, BMP and TIFF pictures work. If it is a HEIC photo this phone cannot open, save it as JPEG and choose it again.';

  @override
  String get signPhotoTooLarge => 'This image is too large to use.';

  @override
  String get stampAdd => 'Add text';

  @override
  String get stampTitle => 'Add text';

  @override
  String get stampText => 'Text';

  @override
  String get stampHint => 'For example Paid, your initials or a date';

  @override
  String get stampToday => 'Use today\'s date';

  @override
  String get stampPlace => 'Place on the page';

  @override
  String get signTextTooLong =>
      'Keep the text to 100 characters, and not empty.';

  @override
  String get signTextUnsupported =>
      'The text has a character that cannot be drawn yet. Latin, Greek and Cyrillic letters work.';

  @override
  String get signRemove => 'Remove';

  @override
  String get signPlacementLabel => 'Signature or text on the page';

  @override
  String get signCancelled => 'Stopped. Nothing was created.';

  @override
  String get signEmptyDrawing => 'Draw your signature first.';

  @override
  String get signSignatureMissing =>
      'That signature was deleted. Choose another.';

  @override
  String get signOutOfBounds => 'Keep the signature inside the page.';

  @override
  String get signDocumentMissing => 'This scan or page no longer exists.';

  @override
  String get signPageUnreadable =>
      'A page could not be read, so nothing was created.';

  @override
  String signUnexpected(String code) {
    return 'Something went wrong ($code). Nothing was created.';
  }

  @override
  String get trashTitle => 'Recently deleted';

  @override
  String get trashOpen => 'Recently deleted';

  @override
  String get trashEmptyTitle => 'Nothing recently deleted';

  @override
  String trashEmptyMessage(int days) {
    return 'Deleted scans stay here for $days days, then they are removed for good.';
  }

  @override
  String trashDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Removed today',
    );
    return '$_temp0';
  }

  @override
  String get trashRestore => 'Restore';

  @override
  String get trashRemove => 'Delete for good';

  @override
  String get trashRemoveTitle => 'Delete for good?';

  @override
  String trashRemoveMessage(String title) {
    return '“$title” and all its pages will be removed from this device. This can’t be undone.';
  }

  @override
  String get trashEmptyAction => 'Empty Recently deleted';

  @override
  String get trashEmptyConfirmTitle => 'Empty Recently deleted?';

  @override
  String get trashEmptyConfirmMessage =>
      'Every scan here will be removed from this device. This can’t be undone.';

  @override
  String get trashEmptyConfirm => 'Empty';

  @override
  String get trashKeep => 'Keep';

  @override
  String trashRestoredUnfiled(String title) {
    return '“$title” is back in Unfiled scans because its folder no longer exists.';
  }

  @override
  String get trashFailureNotFound =>
      'That scan is no longer in Recently deleted.';

  @override
  String trashFailureUnexpected(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get trashRetry => 'Try again';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsOpen => 'Settings';

  @override
  String get archiveExportTitle => 'Export my data';

  @override
  String get archiveExportHint =>
      'Every scan, saved signature and folder in one open ZIP file.';

  @override
  String get archiveImportTitle => 'Import data';

  @override
  String get archiveImportHint =>
      'Add scans from a Brick Scan archive. Nothing here is replaced.';

  @override
  String get archiveNotEncrypted =>
      'The archive is not encrypted. Anyone who has the file can open your scans.';

  @override
  String get archiveEverything => 'Everything';

  @override
  String get archiveChooseFolders => 'Choose folders';

  @override
  String get archiveExportAction => 'Export';

  @override
  String archiveFileName(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Brick Scan $dateString';
  }

  @override
  String get archiveExporting => 'Writing the archive';

  @override
  String get archiveImporting => 'Adding scans';

  @override
  String get archiveStop => 'Stop';

  @override
  String archiveReviewMessage(
    int documents,
    int pages,
    int folders,
    DateTime created,
    String writer,
  ) {
    final intl.DateFormat createdDateFormat = intl.DateFormat.yMMMd(localeName);
    final String createdString = createdDateFormat.format(created);

    String _temp0 = intl.Intl.pluralLogic(
      documents,
      locale: localeName,
      other: '$documents scans',
      one: '1 scan',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pages',
      one: '1 page',
    );
    String _temp2 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders folders',
      one: '1 folder',
      zero: 'no folders',
    );
    return '$_temp0 with $_temp1 in $_temp2, made $createdString by $writer.';
  }

  @override
  String get archiveImportAction => 'Import';

  @override
  String get archiveNotNow => 'Not now';

  @override
  String archiveExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The archive with $count scans is ready.',
      one: 'The archive with 1 scan is ready.',
      zero: 'The archive is ready, with no scans in it.',
    );
    return '$_temp0';
  }

  @override
  String archiveImported(int count, int refused) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scans were added.',
      one: '1 scan was added.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      refused,
      locale: localeName,
      other: '$refused items could not be read.',
      one: '1 item could not be read.',
      zero: '',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get archiveDone => 'Done';

  @override
  String get archiveCancelled => 'Stopped.';

  @override
  String get archiveNotRecognised => 'This file is not a Brick Scan archive.';

  @override
  String get archiveNewerVersion =>
      'This archive was made by a newer version of Brick Scan. Update the app to import it.';

  @override
  String get archiveDamaged =>
      'This archive is damaged, so nothing was imported.';

  @override
  String get archiveNotWritten =>
      'The archive could not be written. Check the free space and try again.';

  @override
  String get archiveFolderMissing =>
      'One of the chosen folders no longer exists.';

  @override
  String archiveUnexpected(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get documentsImportTitle => 'Import from files';

  @override
  String get documentsImportImages => 'Images, as one scan';

  @override
  String get documentsImportPdfs => 'PDF files, one scan each';

  @override
  String get documentFailurePdfPageFixed =>
      'Pages from a PDF can be turned, moved and deleted, but not cropped or recoloured.';

  @override
  String get pdfImportUntitled => 'Imported PDF';

  @override
  String get pdfImportSummaryTitle => 'Import finished';

  @override
  String pdfImportSummary(int imported, int refused) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported files were imported.',
      one: '1 file was imported.',
      zero: 'No files were imported.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      refused,
      locale: localeName,
      other: '$refused files could not be imported.',
      one: '1 file could not be imported.',
      zero: '',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get pdfImportNotSupported => 'This file is not a PDF.';

  @override
  String get pdfImportDamaged => 'This PDF is damaged and could not be read.';

  @override
  String get pdfImportProtected =>
      'This PDF is protected by a password or encrypted.';

  @override
  String get pdfImportTooLarge => 'This PDF is larger than 200 MB.';

  @override
  String get pdfImportTooManyPages => 'This PDF has more than 500 pages.';

  @override
  String get pdfImportFolderMissing => 'The folder no longer exists.';

  @override
  String pdfImportUnexpected(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get incomingUnsupported =>
      'Brick Scan can only take in pictures and PDF files, so nothing was added.';

  @override
  String get incomingTooLarge =>
      'That file is too big, so nothing was added. A picture can be up to 50 MB and a PDF up to 200 MB.';

  @override
  String incomingTooMany(int count) {
    return 'One document holds up to $count pages, so nothing was added. Send fewer pictures at a time.';
  }

  @override
  String get incomingUnreadable =>
      'The other app did not hand the file over, so nothing was added. Try sending it again.';

  @override
  String capturePagesSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get documentsSection => 'Documents';

  @override
  String get textReading => 'Reading the text';

  @override
  String textPagesRead(int done, int total) {
    return '$done of $total pages read';
  }

  @override
  String get textStop => 'Stop';

  @override
  String get textResume => 'Resume';

  @override
  String get textRetry => 'Try again';

  @override
  String get textRead => 'Read text';

  @override
  String get textDone =>
      'Text read. You can search this document by its words.';

  @override
  String get textWaiting => 'Waiting to read the text.';

  @override
  String textStopped(String pages) {
    return 'Reading stopped. $pages.';
  }

  @override
  String textFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages could not be read.',
      one: '1 page could not be read.',
    );
    return '$_temp0';
  }

  @override
  String get textNotRead => 'The text of this document has not been read yet.';

  @override
  String get textFailureCancelled => 'Reading was stopped.';

  @override
  String get textFailureBusy =>
      'Another task is running. Try again when it has finished.';

  @override
  String get textFailureMissing => 'This document is no longer here.';

  @override
  String get textFailureLanguage => 'This language cannot be read yet.';

  @override
  String textFailureUnexpected(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get searchOpen => 'Search';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchField => 'Words to find';

  @override
  String get searchHint => 'For example invoice march';

  @override
  String get searchEverywhere => 'All folders';

  @override
  String get searchResults => 'Documents';

  @override
  String get searchTitleMatch => 'Found in the title';

  @override
  String get searchStartTitle => 'Find a document';

  @override
  String get searchStartMessage =>
      'Type words from a title or from the pages. Capital letters and accents do not matter.';

  @override
  String get searchNothingTitle => 'Nothing found';

  @override
  String get searchNothingStillReading =>
      'Some documents are still being read. Until then they are found by title only.';

  @override
  String get exportKindText => 'Text';

  @override
  String get exportTextPlain => 'Plain text';

  @override
  String get exportTextWord => 'Word';

  @override
  String get exportTextWithImages => 'Put each page image above its text';

  @override
  String exportTextPageMarker(String page) {
    return 'Page $page';
  }

  @override
  String exportTextUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pages have not been read yet and will be empty in the file.',
      one: '1 page has not been read yet and will be empty in the file.',
    );
    return '$_temp0';
  }

  @override
  String get textFailureNotRead =>
      'The text of this document has not been read yet. Read it first, then try again.';

  @override
  String get textFailureManyPages =>
      'A contact can be made from a document with one page.';

  @override
  String get textFailureContactEmpty =>
      'Fill in at least a name, an organisation, a phone number or an email address.';

  @override
  String get textFailureNotWritten => 'The file could not be written.';

  @override
  String get titleIdeasLabel => 'Suggested titles';

  @override
  String titleIdeaDated(String heading, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$heading $dateString';
  }

  @override
  String get contactMenu => 'Make a contact';

  @override
  String get contactTitle => 'Contact from this card';

  @override
  String get contactReading => 'Looking for the details';

  @override
  String get contactName => 'Name';

  @override
  String get contactOrganisation => 'Organisation';

  @override
  String get contactJobTitle => 'Job title';

  @override
  String get contactPhones => 'Phone numbers, separated by commas';

  @override
  String get contactEmails => 'Email addresses, separated by commas';

  @override
  String get contactWeb => 'Web address';

  @override
  String get contactAddress => 'Postal address';

  @override
  String get contactShare => 'Share as a contact file';

  @override
  String foundTitle(String query) {
    return 'Found: $query';
  }

  @override
  String foundPosition(int match, int total, int page) {
    return 'Match $match of $total, page $page';
  }

  @override
  String foundOnPage(int count, int focused, String text) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches on this page, match $focused in focus',
      one: '1 match on this page',
    );
    return '$_temp0: $text';
  }

  @override
  String get foundPrevious => 'Previous';

  @override
  String get foundNext => 'Next';

  @override
  String get foundNothingTitle => 'No match on the pages';

  @override
  String get foundNothingMessage =>
      'The words may be in the title, or in text that came with an imported PDF, which cannot be shown on the page yet.';

  @override
  String textChipReading(int done, int total) {
    return 'Reading $done of $total';
  }

  @override
  String get textChipWaiting => 'Waiting to read';

  @override
  String get textChipDone => 'Text read';

  @override
  String get textChipStopped => 'Reading stopped';

  @override
  String get textChipFailed => 'Not all read';

  @override
  String get lockTitle => 'Brick Scan is locked';

  @override
  String get lockMessage =>
      'Unlock with your fingerprint, your face or the passcode of this device.';

  @override
  String get lockRefused =>
      'Not unlocked. Your documents are untouched. Try again when you are ready.';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get lockReason => 'Unlock Brick Scan';

  @override
  String get lockSetting => 'App lock';

  @override
  String get lockSettingHint =>
      'Ask for your fingerprint, face or device passcode before showing your documents.';

  @override
  String get lockSettingUnavailable =>
      'Set a passcode, fingerprint or face on this device first. The app lock uses it.';

  @override
  String get lockDelayLabel => 'Lock after leaving the app';

  @override
  String get lockDelayAtOnce => 'At once';

  @override
  String lockDelayMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count min',
      one: 'After 1 min',
    );
    return '$_temp0';
  }

  @override
  String get markupAction => 'Mark up';

  @override
  String get markupTitle => 'Mark up';

  @override
  String get markupLoading => 'Opening the page';

  @override
  String get markupPageLabel => 'Page to mark up';

  @override
  String get markupHighlighter => 'Highlighter';

  @override
  String get markupPen => 'Pen';

  @override
  String get markupNote => 'Note';

  @override
  String get markupMove => 'Move';

  @override
  String get markupRemove => 'Remove';

  @override
  String get markupToolsLabel => 'Tool';

  @override
  String get markupColoursLabel => 'Colour';

  @override
  String get markupWidthsLabel => 'Width';

  @override
  String get markupColourInk => 'Ink';

  @override
  String get markupColourRed => 'Red';

  @override
  String get markupColourBlue => 'Blue';

  @override
  String get markupColourGreen => 'Green';

  @override
  String get markupColourYellow => 'Yellow';

  @override
  String get markupColourPink => 'Pink';

  @override
  String get markupWidthThin => 'Thin';

  @override
  String get markupWidthMedium => 'Medium';

  @override
  String get markupWidthThick => 'Thick';

  @override
  String get markupUndo => 'Undo';

  @override
  String get markupList => 'Markings';

  @override
  String get markupHide => 'Hide markings';

  @override
  String get markupHideHint =>
      'They stay on the page and come back when you turn this off.';

  @override
  String get markupHintDraw => 'Draw on the page with your finger.';

  @override
  String get markupHintNote => 'Tap the page where the note belongs.';

  @override
  String get markupHintMove => 'Tap a marking, then drag it or use the arrows.';

  @override
  String get markupHintRemove => 'Tap a marking to remove it.';

  @override
  String get markupHintHidden =>
      'Markings are hidden. Turn them back on to edit.';

  @override
  String markupPenLabel(String colour) {
    return '$colour pen stroke';
  }

  @override
  String markupHighlightLabel(String colour) {
    return '$colour highlight';
  }

  @override
  String markupNoteLabel(String colour, String words) {
    return '$colour note: $words';
  }

  @override
  String get markupNoteTitle => 'Note';

  @override
  String get markupNoteText => 'Note text';

  @override
  String get markupNoteHint =>
      'Only you see this in the app. It is exported as a PDF note.';

  @override
  String get markupNoteSave => 'Save note';

  @override
  String get markupNoteAtCentre => 'Add a note at the centre of the page';

  @override
  String get markupListEmpty => 'Nothing is marked on this page yet.';

  @override
  String get markupEdit => 'Edit the note';

  @override
  String get markupDelete => 'Delete this marking';

  @override
  String get markupNudgeUp => 'Move up';

  @override
  String get markupNudgeDown => 'Move down';

  @override
  String get markupNudgeLeft => 'Move left';

  @override
  String get markupNudgeRight => 'Move right';

  @override
  String get markupPageMissing => 'This page no longer exists.';

  @override
  String get markupPageUnreadable => 'This page could not be opened.';

  @override
  String get markupGone => 'That marking was already removed.';

  @override
  String markupTooMany(int count) {
    return 'A page holds at most $count markings. Remove some to add more.';
  }

  @override
  String markupNoteTooLong(int count) {
    return 'A note holds at most $count characters.';
  }

  @override
  String get markupNoteEmpty => 'Write something in the note first.';

  @override
  String get markupInvalid => 'That marking could not be saved.';

  @override
  String markupUnexpected(String code) {
    return 'Marking up failed ($code).';
  }

  @override
  String get exportMarkings => 'Include markings';

  @override
  String get exportMarkingsHint =>
      'Pen and highlighter are drawn on the pages. Notes become PDF notes.';

  @override
  String get exportImagesMarkingsNote =>
      'Pen and highlighter are drawn on the images. Notes are left out.';

  @override
  String get exportCopyToPages => 'Copy to other pages';

  @override
  String get exportFindWords => 'Find words';

  @override
  String get exportFindLabel => 'Words to black out';

  @override
  String get exportFindAction => 'Black out every match';

  @override
  String get exportFindNote =>
      'Each line where the words appear gets a black box. Recognised text can miss words, so check every page.';

  @override
  String get exportFindNone => 'No matches.';

  @override
  String exportFindCount(int count, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pages',
      one: '1 page',
    );
    return '$_temp0 on $_temp1. Check each page, because recognised text can miss words.';
  }

  @override
  String get exportPrintSent => 'Sent to the printer.';

  @override
  String get exportSaveAsPdf => 'Save as PDF instead';

  @override
  String get exportCancelPrinting => 'Cancel printing';

  @override
  String get exportImportedHeader => 'Imported';

  @override
  String get exportImportAdviceNotSupported =>
      'Only PDF files can be brought in here. Save the file as a PDF in the app that made it, then try again.';

  @override
  String get exportImportAdviceDamaged =>
      'Ask the sender for a new copy of the file.';

  @override
  String get exportImportAdviceProtected =>
      'Open it in an app that knows the password, save a copy without a password, and bring that copy in.';

  @override
  String get exportImportAdviceTooBig =>
      'Split it into smaller files in another app first, then bring in each part.';

  @override
  String get exportImportAdviceFolder =>
      'Go back to the library and import into a folder that still exists.';

  @override
  String get exportImportAdviceUnexpected =>
      'Try again. If it keeps happening, the file may use a feature Brick Scan cannot read.';

  @override
  String get exportTurnLeft => 'Turn left';

  @override
  String get exportTurnRight => 'Turn right';

  @override
  String exportTurned(int degrees) {
    return 'Turned $degrees degrees';
  }

  @override
  String get exportClose => 'Close';

  @override
  String exportDocumentsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return '$_temp0';
  }

  @override
  String get exportFormatImages => 'Images';

  @override
  String get exportFormatWord => 'Word';

  @override
  String get exportFileName => 'File name';

  @override
  String exportFileNameHint(String extension) {
    return 'The file ends in .$extension';
  }

  @override
  String get exportFileNameStemHint => 'Page numbers are added after the name';

  @override
  String get exportFileNameEmpty =>
      'The document title will be used as the name.';

  @override
  String get exportPageSize => 'Page size';

  @override
  String get exportFileSize => 'File size';

  @override
  String get exportFullQuality => 'Full quality';

  @override
  String exportUnderSize(double size) {
    final intl.NumberFormat sizeNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 2,
        );
    final String sizeString = sizeNumberFormat.format(size);

    return 'Under $sizeString MB';
  }

  @override
  String get exportFitUnder => 'Fit under a size';

  @override
  String get exportFitUnderLabel => 'Largest file size in megabytes';

  @override
  String exportReadySize(int size) {
    return '$size MB';
  }

  @override
  String get exportDone => 'Done';

  @override
  String get exportTextLayer => 'Make text searchable in the PDF';

  @override
  String exportTextLayerReading(int done, int total) {
    return 'Text is still being read, $done of $total pages';
  }

  @override
  String get exportPages => 'Pages';

  @override
  String exportPagesAll(int count) {
    return 'All $count';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$count of $total';
  }

  @override
  String get exportPagesSelectAll => 'Select all';

  @override
  String get exportPagesSelectNone => 'Select none';

  @override
  String exportPageCheck(int page) {
    return 'Page $page';
  }

  @override
  String get exportImageType => 'Image type';

  @override
  String get exportJpegNote => 'Smaller files, good for photos';

  @override
  String get exportPngNote => 'Exact pixels, larger files';

  @override
  String get exportPasswordRow => 'Password';

  @override
  String get exportPasswordSet => 'Password set';

  @override
  String get exportPasswordRemove => 'Remove password';

  @override
  String get exportPasswordShow => 'Show password';

  @override
  String get exportPasswordUse => 'Use this password';

  @override
  String get exportPasswordCancel => 'Cancel';

  @override
  String get exportWatermarkRow => 'Watermark';

  @override
  String get exportWatermarkNone => 'None';

  @override
  String get exportWatermarkRemove => 'Remove watermark';

  @override
  String exportWatermarkLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters left',
      one: '1 character left',
    );
    return '$_temp0';
  }

  @override
  String exportWatermarkPreview(int page) {
    return 'Preview of page $page with the watermark';
  }

  @override
  String get exportTextNote => 'The file holds the words, not the page layout.';

  @override
  String get exportNoText => 'This document has no recognised text yet.';

  @override
  String get exportFinishReading => 'Finish reading first';

  @override
  String get exportFinishReadingNote =>
      'Unread pages are read before the file is made';

  @override
  String get exportWhatIsReady => 'Export what is ready';

  @override
  String get exportWhatIsReadyNote => 'Unread pages are empty in the file';

  @override
  String get exportShare => 'Share';

  @override
  String get exportSave => 'Save to files';

  @override
  String get exportPrint => 'Print';

  @override
  String get exportPrintNote =>
      'Printing leaves out the password and the size limit.';

  @override
  String exportStepPages(int done, int total) {
    return 'Preparing page $done of $total';
  }

  @override
  String exportStepReading(int done, int total) {
    return 'Reading text, page $done of $total';
  }

  @override
  String exportStepDocument(int number, int count) {
    return 'Document $number of $count';
  }

  @override
  String get exportCancelExport => 'Cancel export';

  @override
  String exportSaved(double size) {
    final intl.NumberFormat sizeNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 2,
        );
    final String sizeString = sizeNumberFormat.format(size);

    return 'Saved, $sizeString MB.';
  }

  @override
  String get exportShared => 'Shared.';

  @override
  String get exportNoPrinter =>
      'Printing is not available on this device. Share the PDF or save it instead.';

  @override
  String get exportSplitTitle => 'Split into documents';

  @override
  String get exportSplitClose => 'Close split';

  @override
  String get exportSplitWorking => 'Making the new documents';

  @override
  String get exportSplitMissing => 'This document no longer exists.';

  @override
  String get exportSplitDiscardTitle => 'Discard this split?';

  @override
  String get exportSplitDiscardMessage =>
      'The ranges and groups you made will be lost. Nothing has been changed.';

  @override
  String exportSplitDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new documents made.',
      one: '1 new document made.',
    );
    return '$_temp0 The original is unchanged.';
  }

  @override
  String get exportSplitModeRanges => 'Type ranges';

  @override
  String get exportSplitModePick => 'Pick pages';

  @override
  String get exportSplitModeEach => 'Every page';

  @override
  String get exportSplitRangesLabel => 'Page ranges, for example 1-2, 3-6';

  @override
  String exportSplitRangesInvalid(int count) {
    return 'Use page numbers from 1 to $count, with commas between ranges such as 1-2, 3-6.';
  }

  @override
  String exportSplitEachNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Each of the $count pages becomes its own document.',
      one: '1 page becomes its own document.',
    );
    return '$_temp0';
  }

  @override
  String exportSplitPickHint(int number) {
    return 'Tap or drag over pages to put them in group $number.';
  }

  @override
  String exportSplitNewGroup(int number) {
    return 'Start group $number';
  }

  @override
  String exportSplitPageInGroup(int page, int number) {
    return 'Page $page, in group $number';
  }

  @override
  String exportSplitPageFree(int page) {
    return 'Page $page, in no group';
  }

  @override
  String exportSplitGroupBadge(int number) {
    return 'Group $number';
  }

  @override
  String get exportSplitGroupGap =>
      'Each group must be pages next to each other. Take out the gap or start a new group.';

  @override
  String get exportSplitEmpty => 'Type ranges or pick pages';

  @override
  String exportSplitResultHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return '$_temp0';
  }

  @override
  String exportSplitResultRow(int number, int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pages $first to $last, $count pages',
      one: 'page $first',
    );
    return 'Document $number, $_temp0';
  }

  @override
  String exportSplitPreviewPage(int page, int number) {
    return 'Page $page in document $number';
  }

  @override
  String exportSplitPartPage(String title, int page) {
    return '$title (page $page)';
  }

  @override
  String exportSplitPartPages(String title, int first, int last) {
    return '$title (pages $first-$last)';
  }

  @override
  String get exportSplitKeepNote => 'The original stays as it is.';

  @override
  String get exportSplitTooMany =>
      'A split cannot make more documents than the original has pages.';

  @override
  String exportSplitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Make $count documents',
      one: 'Make 1 document',
      zero: 'Split',
    );
    return '$_temp0';
  }

  @override
  String get exportViewerClose => 'Close preview';

  @override
  String exportViewerPosition(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String exportPageOfDocument(int page, String title) {
    return 'Page $page of $title, preview';
  }

  @override
  String get exportMoveUp => 'Move up';

  @override
  String get exportMoveDown => 'Move down';

  @override
  String get exportUndo => 'Undo';

  @override
  String get exportDiscard => 'Discard';

  @override
  String get exportKeepEditing => 'Keep editing';

  @override
  String get exportTryAgain => 'Try again';

  @override
  String get exportToolBusy =>
      'Another task is running on this document. Try again when it has finished.';

  @override
  String get exportMergeTitle => 'Merge documents';

  @override
  String get exportMergeClose => 'Close merge';

  @override
  String get exportMergeStepChoose => 'Choose';

  @override
  String get exportMergeStepOrder => 'Order';

  @override
  String get exportMergeSearch => 'Find documents to merge';

  @override
  String get exportMergeSearchClear => 'Clear search';

  @override
  String get exportMergeNoMatch => 'No documents match';

  @override
  String get exportMergeNoFolder => 'No folder';

  @override
  String exportMergeFolderLabel(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return 'Folder $name, $_temp0';
  }

  @override
  String exportMergeFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return '$_temp0';
  }

  @override
  String get exportMergeFold => 'Hide';

  @override
  String get exportMergeUnfold => 'Show';

  @override
  String exportMergeRowLabel(String title, int count, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$title, $_temp0, in $folder';
  }

  @override
  String exportMergePosition(int position) {
    String _temp0 = intl.Intl.pluralLogic(
      position,
      locale: localeName,
      other: 'No. $position',
    );
    return '$_temp0';
  }

  @override
  String exportMergeChooseDocument(String title) {
    return 'Choose $title';
  }

  @override
  String exportMergeRemoved(String title) {
    return '$title was taken out of the merge.';
  }

  @override
  String get exportMergeAddMore => 'Add documents';

  @override
  String get exportMergeTitleLabel => 'Title of the merged document';

  @override
  String get exportMergeFolder => 'Save in folder';

  @override
  String exportMergeMoved(int position, int total) {
    return 'Now $position of $total';
  }

  @override
  String exportMergeRemove(String title) {
    return 'Take $title out of the merge';
  }

  @override
  String exportMergeRowMenu(String title) {
    return 'More for $title';
  }

  @override
  String exportMergeReorder(String title) {
    return 'Reorder $title';
  }

  @override
  String exportMergedPage(int page, int total) {
    return 'Merged page $page of $total, preview';
  }

  @override
  String exportMergedPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages in total',
      one: '1 page in total',
    );
    return '$_temp0';
  }

  @override
  String get exportMergePreviewEyebrow => 'Merged order';

  @override
  String get exportMergeDiscardTitle => 'Discard this merge?';

  @override
  String get exportMergeDiscardMessage =>
      'Your choices and order will be lost. Nothing has been changed.';

  @override
  String get exportMergeDone =>
      'Merged document made. The originals are unchanged.';

  @override
  String get exportMergeWorking => 'Copying pages into the merged document';

  @override
  String get exportMergeChooseTwo => 'Choose at least two documents';

  @override
  String exportMergeOverLimit(int limit) {
    return 'A document can hold up to $limit pages. Take a document out to merge.';
  }

  @override
  String exportMergeChosen(int count, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
      zero: 'Nothing chosen yet',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pages',
      one: '1 page',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String exportMergeAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Merge $count documents',
    );
    return '$_temp0';
  }

  @override
  String exportMergeNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Next, order $count documents',
      one: 'Next',
      zero: 'Next',
    );
    return '$_temp0';
  }

  @override
  String get exportMergeNothingMessage =>
      'Scan or import another document first, then merge.';

  @override
  String get exportMergeListUnavailable =>
      'Your documents could not be listed. Try again.';

  @override
  String get eraseAction => 'Erase';

  @override
  String get eraseTitle => 'Erase';

  @override
  String get eraseLoading => 'Opening the page';

  @override
  String get erasePageLabel => 'Page to erase on';

  @override
  String get eraseHint =>
      'Paint over what should go. The original photo keeps it, so use Redact to hide something for good.';

  @override
  String get eraseAppliedHint =>
      'This is the erased page. Keep it, or go back and change the painted area.';

  @override
  String get erasePaint => 'Paint';

  @override
  String get eraseUnpaint => 'Unpaint';

  @override
  String get eraseToolsLabel => 'Tool';

  @override
  String get eraseBrushLabel => 'Brush size';

  @override
  String get eraseBrushSmall => 'Small';

  @override
  String get eraseBrushMedium => 'Medium';

  @override
  String get eraseBrushLarge => 'Large';

  @override
  String get eraseUndo => 'Undo';

  @override
  String get eraseClear => 'Clear all';

  @override
  String get eraseAddBox => 'Add a box';

  @override
  String get eraseBoxLabel => 'Box to erase';

  @override
  String get eraseBoxLeft => 'Move the box left';

  @override
  String get eraseBoxRight => 'Move the box right';

  @override
  String get eraseBoxUp => 'Move the box up';

  @override
  String get eraseBoxDown => 'Move the box down';

  @override
  String get eraseBoxWider => 'Make the box wider';

  @override
  String get eraseBoxNarrower => 'Make the box narrower';

  @override
  String get eraseBoxTaller => 'Make the box taller';

  @override
  String get eraseBoxShorter => 'Make the box shorter';

  @override
  String get eraseApply => 'Erase the painted area';

  @override
  String get eraseWorking => 'Filling from the paper around it';

  @override
  String get eraseKeep => 'Keep';

  @override
  String get eraseRepaint => 'Change the painted area';

  @override
  String get eraseShowBefore => 'Show before';

  @override
  String erasePaintedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count painted strokes',
      one: '1 painted stroke',
      zero: 'Nothing is painted',
    );
    return '$_temp0';
  }

  @override
  String get erasePageMissing => 'This page no longer exists.';

  @override
  String get erasePageUnreadable => 'This page could not be opened.';

  @override
  String get eraseNotScanned => 'Only scanned pages can be erased.';

  @override
  String get eraseTooLarge =>
      'The painted area covers more than half of the page, so there is too little paper left to fill it from.';

  @override
  String get eraseInvalid => 'That painted area could not be used.';

  @override
  String eraseUnexpected(String code) {
    return 'Erasing failed ($code).';
  }

  @override
  String get cornersErasedNote =>
      'This page has erased areas. After moving the corners, check them in Erase.';

  @override
  String get flattenAction => 'Flatten curved page';

  @override
  String get flattenStop => 'Stop flattening';

  @override
  String get flattenTitle => 'Flatten';

  @override
  String get flattenLooking => 'Looking at the lines on the page';

  @override
  String get flattenHint =>
      'This is the page with its lines made level. Keep it, or go back to leave the page as it was.';

  @override
  String get flattenKeep => 'Keep flattened';

  @override
  String get flattenShowBefore => 'Show before';

  @override
  String get flattenBeforeLabel => 'The page as it is now';

  @override
  String get flattenAfterLabel => 'The flattened page';

  @override
  String get flattenUnchanged => 'The page is unchanged.';

  @override
  String get flattenPageMissing => 'This page no longer exists.';

  @override
  String get flattenDocumentMissing => 'This document no longer exists.';

  @override
  String get flattenPageUnreadable => 'This page could not be opened.';

  @override
  String get flattenNotScanned => 'Only scanned pages can be flattened.';

  @override
  String get flattenNothingToGoBy =>
      'This page cannot be flattened. It has too few lines of text to tell how it curves.';

  @override
  String flattenUnexpected(String code) {
    return 'Flattening failed ($code).';
  }

  @override
  String get flattenAllMenu => 'Flatten every page';

  @override
  String get flattenAllTitle => 'Flatten every page';

  @override
  String get flattenAllHint =>
      'Each page is checked for curved lines and levelled. Pages that cannot be flattened are left as they are. The original photos are kept.';

  @override
  String get flattenAllStart => 'Start flattening';

  @override
  String get flattenAllStop => 'Stop flattening every page';

  @override
  String get flattenAllCancel => 'Cancel';

  @override
  String flattenAllProgress(int done, int total) {
    return 'Page $done of $total';
  }

  @override
  String flattenAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages are flattened',
      one: '1 page is flattened',
      zero: 'No page was flattened',
    );
    return '$_temp0';
  }

  @override
  String flattenAllStopped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages are back as they were',
      one: '1 page is back as it was',
    );
    return '$_temp0';
  }

  @override
  String flattenAllCancelled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cancelled after $count pages',
      one: 'Cancelled after 1 page',
      zero: 'Cancelled before any page was changed',
    );
    return '$_temp0';
  }

  @override
  String flattenAllRefused(int count, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pages $pages could not be flattened and were left as they are',
      one: 'Page $pages could not be flattened and was left as it is',
    );
    return '$_temp0';
  }

  @override
  String get flattenPageSeparator => ', ';

  @override
  String get finderMenu => 'Find documents in photos';

  @override
  String get finderTitle => 'Find documents in photos';

  @override
  String get finderIntroTitle => 'Look through your photos for documents';

  @override
  String get finderIntroMessage =>
      'Brick Scan checks the photos on this device for papers, receipts, cards and whiteboards. The check happens on this device only, and nothing in your photo library is changed or deleted.';

  @override
  String get finderIntroContinue => 'Continue';

  @override
  String get finderIntroCancel => 'Not now';

  @override
  String get finderDeniedTitle => 'The photo library is off for Brick Scan';

  @override
  String get finderDeniedMessage =>
      'You can still pick the photos yourself, or turn on photo access in the system settings.';

  @override
  String get finderPickPhotos => 'Pick photos to import';

  @override
  String get finderOpenSettings => 'Open settings';

  @override
  String get finderLimitedNote =>
      'Brick Scan can see only the photos you shared with it.';

  @override
  String get finderChangeShared => 'Change shared photos';

  @override
  String get finderWindowLabel => 'How far back to look';

  @override
  String get finderWindowThreeMonths => '3 months';

  @override
  String get finderWindowYear => '12 months';

  @override
  String get finderWindowEverything => 'All photos';

  @override
  String get finderHint =>
      'Choose how far back to look, then start. Results appear as they are found.';

  @override
  String get finderStart => 'Find documents';

  @override
  String get finderResume => 'Continue searching';

  @override
  String get finderAfresh => 'Start again';

  @override
  String get finderStop => 'Stop';

  @override
  String finderProgress(int checked, int total) {
    return '$checked of $total photos checked';
  }

  @override
  String finderSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos could not be read and were skipped',
      one: '1 photo could not be read and was skipped',
    );
    return '$_temp0';
  }

  @override
  String finderFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Search finished. $count photos look like documents.',
      one: 'Search finished. 1 photo looks like a document.',
      zero: 'Search finished. No document photos were found in this range.',
    );
    return '$_temp0';
  }

  @override
  String finderMonth(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String finderPhotoLabel(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Photo from $dateString';
  }

  @override
  String finderImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count photos',
      one: 'Import 1 photo',
    );
    return '$_temp0';
  }

  @override
  String get finderDismiss => 'Do not suggest again';

  @override
  String get finderTogether => 'Import as one document';

  @override
  String get finderTogetherHint =>
      'In date order. Otherwise each photo becomes its own document.';

  @override
  String finderImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents made',
      one: '1 document made',
    );
    return '$_temp0';
  }

  @override
  String get finderPhotoUnreadable => 'A photo could not be read.';

  @override
  String finderUnexpected(String code) {
    return 'Finding photos failed ($code).';
  }

  @override
  String get finderForgetTitle => 'Forget reviewed photos';

  @override
  String get finderForgetHint =>
      'Photos you imported or turned down can then be suggested again.';

  @override
  String get finderForgetMessage =>
      'Brick Scan remembers which photos you imported or turned down so it does not suggest them twice. Your photos and documents are not touched.';

  @override
  String get finderForgetConfirm => 'Forget';

  @override
  String get finderForgetCancel => 'Keep';

  @override
  String finderForgotten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos forgotten',
      one: '1 photo forgotten',
      zero: 'Nothing was remembered',
    );
    return '$_temp0';
  }

  @override
  String get vaultHomeTitle => 'BrickScan Vault';

  @override
  String get vaultHomeSubtitle => 'Encrypted · 100% on this phone';

  @override
  String get vaultSearchHint => 'Search names or text in your scans';

  @override
  String vaultDocsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count docs',
      one: '1 doc',
    );
    return '$_temp0 · local';
  }

  @override
  String get vaultScanDocument => 'Scan document';

  @override
  String get vaultImport => 'Import into this folder';

  @override
  String docPagesShort(int count) {
    return '$count pp';
  }

  @override
  String get docKindPdf => 'PDF';

  @override
  String docChanged(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get captureClose => 'Close the camera';

  @override
  String get reviewEditPage => 'Edit page';

  @override
  String reviewPageOf(int number, int count) {
    return 'Page $number of $count';
  }

  @override
  String reviewPixels(int width, int height) {
    return '$width × $height px';
  }

  @override
  String reviewMeta(String page, String size, String look) {
    return '$page · $size · $look';
  }

  @override
  String get editingUndo => 'Undo';

  @override
  String get editingRedo => 'Redo';

  @override
  String editingUndone(String what) {
    return 'Undone: $what';
  }

  @override
  String editingRedone(String what) {
    return 'Redone: $what';
  }

  @override
  String get editingKindLook => 'Look changed';

  @override
  String get editingKindSize => 'Page size changed';

  @override
  String get editingKindRotate => 'Page turned';

  @override
  String get editingKindCorners => 'Corners changed';

  @override
  String get editingKindOrder => 'Pages moved';

  @override
  String get editingKindFlatten => 'Flattening changed';

  @override
  String get editingKindAdjust => 'Brightness and contrast changed';

  @override
  String get editingKindTrim => 'Trim changed';

  @override
  String get documentFailureTrimTooSmall =>
      'That trim is too small to read. Make the frame larger.';

  @override
  String get documentFailureInvalidTrim =>
      'The trim has to stay inside the page.';

  @override
  String get adjustBrightness => 'Brightness';

  @override
  String get adjustContrast => 'Contrast';

  @override
  String get adjustUnchanged => 'Unchanged';

  @override
  String adjustLighter(int amount) {
    return 'Lighter by $amount';
  }

  @override
  String adjustDarker(int amount) {
    return 'Darker by $amount';
  }

  @override
  String adjustMoreContrast(int amount) {
    return 'More contrast by $amount';
  }

  @override
  String adjustLessContrast(int amount) {
    return 'Less contrast by $amount';
  }

  @override
  String get adjustResetBrightness => 'Reset brightness';

  @override
  String get adjustResetContrast => 'Reset contrast';

  @override
  String get adjustLookEveryPage =>
      'Use this look, brightness and contrast for every page';

  @override
  String lookEditorPage(int number, String look, int brightness, int contrast) {
    return 'Page $number, look $look, brightness $brightness, contrast $contrast';
  }

  @override
  String get lookEditorLooks => 'Looks';

  @override
  String get lookEditorRendering => 'Making this look';

  @override
  String get trimApply => 'Apply trim';

  @override
  String get trimWholePage => 'Keep whole page';

  @override
  String get trimShape => 'Trim shape';

  @override
  String get trimShapeFree => 'Free';

  @override
  String trimShapePreset(String size) {
    return 'Like $size';
  }

  @override
  String get trimShapeSquare => 'Square';

  @override
  String get trimHint =>
      'Trim keeps the straightened page and cuts away its edges. Drag the frame, its corners or its edges.';

  @override
  String get trimTooSmall =>
      'The frame is too small to read. Make it larger to apply the trim.';

  @override
  String get trimFrame => 'Trim frame';

  @override
  String get trimFrameChosen => 'Frame chosen';

  @override
  String get trimNudgePad => 'Move the chosen part of the frame';

  @override
  String get trimRemovedNotice =>
      'The trim no longer fitted the new corners, so it was removed. Undo brings it back.';

  @override
  String get cropChoiceTitle => 'Crop';

  @override
  String get editingTurnRight => 'Turn right';

  @override
  String get editingTurnLeft => 'Turn left';

  @override
  String get editingTurnHalf => 'Turn upside down';

  @override
  String get editingTrim => 'Trim edges';

  @override
  String get editingBrightness => 'Brightness and contrast';

  @override
  String editingUnavailable(String tool) {
    return '$tool (not available yet)';
  }

  @override
  String get editingUnavailableReason =>
      'This tool needs a storage update that is not in this version yet. Nothing was changed.';

  @override
  String editingNotForPdf(String tool) {
    return '$tool (not for PDF pages)';
  }

  @override
  String get editingNotForPdfReason =>
      'This page comes from a PDF. PDF pages can be turned, moved, marked up and deleted; the other tools need a scanned page.';

  @override
  String editingNotForCard(String tool) {
    return '$tool (not for ID card pages)';
  }

  @override
  String get editingNotForCardReason =>
      'This page holds both sides of a card, so it keeps the card’s size and is not split, erased or flattened.';

  @override
  String get editingArrangePages => 'Arrange pages';

  @override
  String get editingLastPage =>
      'A document needs at least one page. Delete the document instead.';

  @override
  String get editingSizeEveryPage => 'Use this size for every page';

  @override
  String editingEveryProgress(int done, int total) {
    return '$done of $total pages';
  }

  @override
  String get editingStop => 'Stop';

  @override
  String get editingSizeTitle => 'Page size';

  @override
  String get editingSizeAutomaticDetail => 'Follows the corners of the page';

  @override
  String editingSizeMillimetres(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String editingSizeInches(String width, String height) {
    return '$width × $height in';
  }

  @override
  String get editingDiscardTitle => 'Discard your changes?';

  @override
  String get editingDiscardMessage =>
      'The changes you made here have not been applied to the page yet.';

  @override
  String get editingKeepEditing => 'Keep editing';

  @override
  String get editingDiscard => 'Discard changes';

  @override
  String get editingApplyChanges => 'Apply changes';

  @override
  String get editingSessionTitle => 'Keep the pages you just scanned?';

  @override
  String editingSessionMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Discarding removes the $count pages you just scanned from this device. This can’t be undone.',
      one: 'Discarding removes the page you just scanned from this device. This can’t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get editingSaveAsDocument => 'Save as document';

  @override
  String editingDiscardPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Discard $count pages',
      one: 'Discard 1 page',
    );
    return '$_temp0';
  }

  @override
  String get editingCancel => 'Cancel';

  @override
  String get editingClose => 'Close';

  @override
  String get editingNoEdges =>
      'No edges were found in this picture, so there is nothing to reset to.';

  @override
  String get editingCornersHint =>
      'Drag a corner or an edge. Tap a corner to move it with the arrow buttons.';

  @override
  String editingCornerChosen(String corner) {
    return '$corner chosen';
  }

  @override
  String get editingNudgePad => 'Move the chosen corner';

  @override
  String get editingSave => 'Save';

  @override
  String get editingDone => 'Done';

  @override
  String get editingCrop => 'Crop';

  @override
  String get editingLook => 'Look';

  @override
  String get editingTurn => 'Turn';

  @override
  String get editingDelete => 'Delete';

  @override
  String get editingMore => 'More';

  @override
  String editingPageAnnounce(int number, int count, String look) {
    return 'Page $number of $count, $look';
  }

  @override
  String get editingPdfNote =>
      'This page comes from a PDF, so fewer tools are offered.';

  @override
  String get editingPreviousPage => 'Previous page';

  @override
  String get editingNextPage => 'Next page';

  @override
  String editingGridTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get editingSelect => 'Select';

  @override
  String get editingSelectAll => 'Select all';

  @override
  String get editingClearSelection => 'Clear selection';

  @override
  String editingSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get editingMoveTo => 'Move to';

  @override
  String get editingMoveToTitle => 'Move to position';

  @override
  String editingMoveToLabel(int count) {
    return 'New position, 1 to $count';
  }

  @override
  String editingMoveToInvalid(int count) {
    return 'Enter a number from 1 to $count.';
  }

  @override
  String get editingMove => 'Move';

  @override
  String editingDeletePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count pages',
      one: 'Delete 1 page',
    );
    return '$_temp0';
  }

  @override
  String editingDeletePagesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count pages?',
      one: 'Delete 1 page?',
    );
    return '$_temp0';
  }

  @override
  String editingDeletePagesMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pages will be removed from this device. This can’t be undone.',
      one: 'The page will be removed from this device. This can’t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get editingDeleteAllRefused =>
      'Every page is chosen. A document needs at least one page, so delete the document instead.';

  @override
  String editingPageTile(int number, String look) {
    return 'Page $number, $look';
  }

  @override
  String get editingKeep => 'Keep';

  @override
  String get documentBack => 'Back';

  @override
  String get documentMore => 'More';

  @override
  String get documentFind => 'Find in scan';

  @override
  String get documentShare => 'Share';

  @override
  String get documentUndo => 'Undo';

  @override
  String get documentToolsLabel => 'Scan tools';

  @override
  String get documentPagesLabel => 'Pages';

  @override
  String documentTitleRename(String title) {
    return '$title. Rename';
  }

  @override
  String documentToolBlocked(String tool, String reason) {
    return '$tool, unavailable: $reason';
  }

  @override
  String get documentToolShare => 'Share';

  @override
  String get documentToolSign => 'Sign';

  @override
  String get documentToolAddPages => 'Add pages';

  @override
  String get documentToolText => 'Text';

  @override
  String get documentToolEditPages => 'Edit pages';

  @override
  String get documentToolCopyText => 'Copy text';

  @override
  String get documentToolFind => 'Find';

  @override
  String get documentToolMerge => 'Merge';

  @override
  String get documentToolSplit => 'Split';

  @override
  String get documentToolRedact => 'Black out';

  @override
  String get documentToolStamps => 'Stamps';

  @override
  String get documentToolWatermark => 'Watermark';

  @override
  String get documentToolPrint => 'Print';

  @override
  String get documentToolRename => 'Rename';

  @override
  String get documentToolMove => 'Move';

  @override
  String get documentToolDelete => 'Delete';

  @override
  String get documentToolInfo => 'Details';

  @override
  String get documentToolRecognition => 'Text reading';

  @override
  String get documentToolContact => 'Make a contact';

  @override
  String get documentToolPageGrid => 'Arrange pages';

  @override
  String get documentToolLargerPages => 'Larger pages';

  @override
  String get documentToolSmallerPages => 'Smaller pages';

  @override
  String get documentBlockOnePage => 'This scan has only one page';

  @override
  String get documentBlockPageLimit => 'This scan has reached 200 pages';

  @override
  String get documentBlockNotOnePage => 'Works on one-page scans only';

  @override
  String get documentBlockNoText => 'No text has been read yet';

  @override
  String get documentBlockLargest => 'Pages are already at their largest';

  @override
  String get documentBlockSmallest => 'Pages are already at their smallest';

  @override
  String get documentBlockNotBuilt => 'Not available in this build yet';

  @override
  String get documentBlockNotInVersion => 'Not available in this version yet';

  @override
  String get documentBlockNoImageClipboard =>
      'Copying images is not supported on this device';

  @override
  String get documentGroupDocument => 'Scan';

  @override
  String get documentGroupText => 'Text';

  @override
  String get documentGroupPages => 'Pages';

  @override
  String get documentGroupTools => 'PDF tools';

  @override
  String get documentGroupRemove => 'Remove';

  @override
  String get documentGroupPage => 'This page';

  @override
  String get documentPageMenuTitle => 'Page options';

  @override
  String get documentCopied => 'Text copied.';

  @override
  String documentCopiedLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unsure lines left out.',
      one: '1 unsure line left out.',
    );
    return '$_temp0';
  }

  @override
  String documentCopiedUnfinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages are not read yet.',
      one: '1 page is not read yet.',
    );
    return '$_temp0';
  }

  @override
  String documentTextReading(int done, int total) {
    return 'Reading text $done of $total';
  }

  @override
  String get documentTextWaiting => 'Waiting to read text';

  @override
  String get documentTextStopped => 'Text reading paused';

  @override
  String documentTextFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages could not be read',
      one: '1 page could not be read',
    );
    return '$_temp0';
  }

  @override
  String get documentTextDone => 'Text ready';

  @override
  String get documentTextNone => 'No text read';

  @override
  String get documentSuggestionsTitle => 'Title ideas from the text';

  @override
  String get documentSuggestionsHide => 'Hide title ideas';

  @override
  String documentPageTile(int number, int count, String state) {
    return 'Page $number of $count, $state. Hold for page tools';
  }

  @override
  String get documentPageTextReady => 'text ready';

  @override
  String get documentPageTextWaiting => 'text not read yet';

  @override
  String get documentPageTextFailed => 'text could not be read';

  @override
  String get documentPageNoText => 'No text on this page';

  @override
  String get documentRenamed => 'Scan renamed';

  @override
  String get documentRenameSave => 'Save';

  @override
  String get documentRenameCancel => 'Cancel';

  @override
  String get documentTitleHint => 'Name this scan';

  @override
  String get documentTitleClear => 'Clear';

  @override
  String get documentTitleEmpty => 'Enter a name';

  @override
  String get documentTitleTooLong => 'Use 80 characters or fewer';

  @override
  String get documentMoveTitle => 'Move to';

  @override
  String get documentNoFolder => 'No folder';

  @override
  String get documentMoved => 'Scan moved';

  @override
  String get documentInfoTitle => 'Details';

  @override
  String get documentInfoClose => 'Close';

  @override
  String get documentInfoPages => 'Pages';

  @override
  String get documentInfoSize => 'Stored size';

  @override
  String get documentInfoSizeNote => 'On this device';

  @override
  String get documentInfoTitleRow => 'Name';

  @override
  String get documentInfoFolder => 'Folder';

  @override
  String get documentInfoKind => 'Made from';

  @override
  String get documentInfoImported => 'Imported PDF';

  @override
  String get documentInfoScanned => 'Camera or photos';

  @override
  String get documentInfoCreated => 'Created';

  @override
  String get documentInfoChanged => 'Last changed';

  @override
  String get documentInfoPageSizes => 'Page size';

  @override
  String get documentInfoMixed => 'Mixed sizes';

  @override
  String get documentInfoLooks => 'Looks';

  @override
  String get documentInfoText => 'Text';

  @override
  String get documentInfoLanguages => 'Text languages';

  @override
  String get documentInfoRecogniser => 'Reader version';

  @override
  String get documentInfoMarkings => 'Signatures and marks';

  @override
  String get documentInfoNone => 'None';

  @override
  String documentSizeKb(String size) {
    return '$size KB';
  }

  @override
  String documentSizeMb(String size) {
    return '$size MB';
  }

  @override
  String get documentRecognitionTitle => 'Text reading';

  @override
  String get documentRecognitionReading => 'Reading text';

  @override
  String get documentRecognitionIdle => 'Text reading';

  @override
  String get documentRecognitionStop => 'Pause';

  @override
  String get documentRecognitionResume => 'Continue reading';

  @override
  String documentRecognitionRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Try $count failed pages again',
      one: 'Try the failed page again',
    );
    return '$_temp0';
  }

  @override
  String get documentRecognitionAgain => 'Read text again';

  @override
  String get documentRecognitionAgainTitle => 'Read all pages again?';

  @override
  String get documentRecognitionAgainMessage =>
      'The current text stays until the new reading of each page is ready.';

  @override
  String get documentRecognitionPages => 'Pages';

  @override
  String get documentReadReady => 'Ready';

  @override
  String get documentReadRunning => 'Reading';

  @override
  String get documentReadWaiting => 'Waiting';

  @override
  String get documentReadStopped => 'Paused';

  @override
  String get documentReadFailed => 'Failed';

  @override
  String get documentLanguagesTitle => 'Text languages';

  @override
  String get documentLanguagesNote =>
      'Choose none to let the reader try every language.';

  @override
  String get documentLanguagesUse => 'Use these languages';

  @override
  String get documentLanguageEn => 'English';

  @override
  String get documentLanguageFr => 'French';

  @override
  String get documentLanguageDe => 'German';

  @override
  String get documentLanguageEs => 'Spanish';

  @override
  String get documentLanguageIt => 'Italian';

  @override
  String get documentLanguagePt => 'Portuguese';

  @override
  String get documentLanguageNl => 'Dutch';

  @override
  String get documentLanguageSv => 'Swedish';

  @override
  String get documentLanguageDa => 'Danish';

  @override
  String get documentLanguageNb => 'Norwegian';

  @override
  String get documentLanguageFi => 'Finnish';

  @override
  String get documentLanguagePl => 'Polish';

  @override
  String get documentLanguageTr => 'Turkish';

  @override
  String get documentLanguageRo => 'Romanian';

  @override
  String get documentLanguageHu => 'Hungarian';

  @override
  String get documentTextTitle => 'Text';

  @override
  String get documentTextShare => 'Share text';

  @override
  String get documentTextEmptyTitle => 'No text yet';

  @override
  String get documentTextEmptyMessage =>
      'Text appears here once the pages have been read.';

  @override
  String get documentOpenPage => 'Open page';

  @override
  String documentPageOf(int number, int count) {
    return 'Page $number of $count';
  }

  @override
  String documentUnsureLine(String text) {
    return 'Unsure: $text';
  }

  @override
  String get documentFindLabel => 'Find';

  @override
  String get documentFindHint => 'Word or phrase';

  @override
  String get documentFindNone => 'No matches';

  @override
  String documentFindCount(int current, int total) {
    return '$current of $total';
  }

  @override
  String get documentFindPrevious => 'Previous match';

  @override
  String get documentFindNext => 'Next match';

  @override
  String get documentFindClose => 'Close find';

  @override
  String get documentGoToPage => 'Go to page';

  @override
  String get documentPreviousPage => 'Previous page';

  @override
  String get documentNextPage => 'Next page';

  @override
  String get documentPageEdit => 'Edit';

  @override
  String get documentPageLook => 'Look';

  @override
  String get documentPageCorners => 'Corners';

  @override
  String get documentPageRotateLeft => 'Rotate left';

  @override
  String get documentPageRotateRight => 'Rotate right';

  @override
  String get documentPageAllTools => 'Page tools';

  @override
  String get documentPageShare => 'Share';

  @override
  String get documentPageText => 'Text';

  @override
  String get documentPageSign => 'Sign this page';

  @override
  String get documentPageCodes => 'Codes on page';

  @override
  String get documentPageBrightness => 'Brightness';

  @override
  String get documentPageTrim => 'Trim edges';

  @override
  String get documentPageCopyImage => 'Copy image';

  @override
  String get documentLookChanged => 'Look changed';

  @override
  String get documentPageRotated => 'Page rotated';

  @override
  String get captureAutoShort => 'Auto';

  @override
  String get captureAutoSwitch => 'Take pictures automatically';

  @override
  String get captureAutoSwitchHint =>
      'A picture is taken when the page is held steady';

  @override
  String get captureSessionHeader => 'Start each scan as';

  @override
  String get captureSessionOne => 'All pages in one document';

  @override
  String get captureSessionEach => 'Each picture its own document';

  @override
  String get captureGridSwitch => 'Framing grid';

  @override
  String get captureImportEdgesSwitch => 'Find edges of imported pictures';

  @override
  String get captureImportEdgesHint => 'Off keeps the whole picture';

  @override
  String get captureLookHeader => 'Look for new pages';

  @override
  String get captureSettingsTitle => 'Scan settings';

  @override
  String get captureSettingsOpen => 'Scan settings';

  @override
  String get captureLightLabel => 'Light';

  @override
  String get captureLightAuto => 'Light: automatic';

  @override
  String get captureLightOn => 'Light: on';

  @override
  String get captureLightOff => 'Light: off';

  @override
  String get captureLightRefused => 'The light is in use by another app';

  @override
  String get captureGuideLabel => 'What you are scanning';

  @override
  String get captureGuideDocument => 'Document';

  @override
  String get captureGuideIdCard => 'ID card';

  @override
  String get captureGuideBook => 'Book';

  @override
  String get captureGuideBusinessCard => 'Business card';

  @override
  String get captureHintPointAtPage => 'Point the camera at a page';

  @override
  String get captureHintMoveCloser => 'Move closer to the page';

  @override
  String get captureHintDark =>
      'Too dark. Turn on the light or find more light';

  @override
  String get captureHintGlare => 'Glare on the page. Tilt the phone a little';

  @override
  String get captureHintTakeByHand =>
      'No page edges found. Take the picture yourself';

  @override
  String get captureHoldStill => 'Hold still';

  @override
  String get captureNextPage => 'Next page';

  @override
  String get captureStillLooking => 'Still looking';

  @override
  String captureAutoPaused(int count) {
    return 'Paused after $count pictures in a row';
  }

  @override
  String get captureKeepGoing => 'Keep going';

  @override
  String get captureDiscardScan => 'Discard this scan';

  @override
  String get captureDiscardScanTitle => 'Discard this scan?';

  @override
  String captureDiscardScanMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This removes the $count pages you took.',
      one: 'This removes the 1 page you took.',
    );
    return '$_temp0 It cannot be undone.';
  }

  @override
  String captureDiscardScanConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Discard $count pages',
      one: 'Discard 1 page',
    );
    return '$_temp0';
  }

  @override
  String get captureCardTurnOver => 'Turn the card over';

  @override
  String get captureNoteIntro =>
      'Hold the phone over a page. Brick takes the picture when it is steady';

  @override
  String captureNoteGuideOn(String guide) {
    return 'Scanning: $guide';
  }

  @override
  String get captureNoteSessionLater => 'This applies from the next picture';

  @override
  String get captureNoteAutoLight => 'The light turned on because it is dark';

  @override
  String captureRetakeBanner(int number) {
    return 'Retaking page $number';
  }

  @override
  String get captureCancelRetake => 'Cancel retake';

  @override
  String get captureCameraView => 'Camera view';

  @override
  String get captureFocusOnPage => 'Focus on the page';

  @override
  String get captureHoldFocus => 'Hold focus and exposure';

  @override
  String get captureZoom => 'Zoom';

  @override
  String captureZoomValue(String value) {
    return '$value×';
  }

  @override
  String get captureImport => 'Import pictures or PDFs';

  @override
  String captureDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return 'Done, save $_temp0';
  }

  @override
  String captureDoneDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return 'Done, $_temp0 saved';
  }

  @override
  String get captureDoneShort => 'Done';

  @override
  String get captureUndoRemove => 'Undo';

  @override
  String get captureRemoved => 'Removed from the scan';

  @override
  String get captureTrayNoPages =>
      'No pages left in this scan. Undo is still offered';

  @override
  String captureCodesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codes found',
      one: '1 code found',
    );
    return '$_temp0';
  }

  @override
  String get captureTrayTitle => 'This scan';

  @override
  String captureTrayPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return 'Show the $_temp0 of this scan';
  }

  @override
  String captureTrayDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return 'Show the $_temp0 of this scan';
  }

  @override
  String get captureTrayPagesStat => 'Pages';

  @override
  String get captureTrayDocumentsStat => 'Documents';

  @override
  String get captureTrayEmpty => 'Nothing scanned yet';

  @override
  String get captureTrayEmptyMessage => 'Pages you take appear here';

  @override
  String captureTrayItem(int number) {
    return 'Item $number';
  }

  @override
  String get captureTrayMade => 'Saved';

  @override
  String get captureTrayFacing => 'Two pages';

  @override
  String get captureMoveEarlier => 'Move earlier';

  @override
  String get captureMoveLater => 'Move later';

  @override
  String get captureSaveFirstTitle => 'Save the pages first?';

  @override
  String captureSaveFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return 'The ID card guide makes its own document. Your $_temp0 will be saved as a document first.';
  }

  @override
  String get captureSaveFirstConfirm => 'Save and continue';

  @override
  String get captureCardStepFront => 'Front';

  @override
  String get captureCardStepBack => 'Back';

  @override
  String get captureCardSteps => 'ID card sides';

  @override
  String get captureCardRetakeFront => 'Retake the front';

  @override
  String get captureCardFrontTitle => 'The card front is not saved yet';

  @override
  String get captureCardKeepFront => 'Keep it as a page';

  @override
  String get captureCardDiscardFront => 'Discard the front';

  @override
  String get captureBookShutter => 'Take two facing pages';

  @override
  String get captureBookRightFirst => 'Right page first';

  @override
  String get captureBusinessShutter => 'Take the business card';

  @override
  String get captureBusinessHint => 'Fit the card inside the frame';

  @override
  String get captureTryAgain => 'Try again';

  @override
  String get captureImportTitle => 'Import';

  @override
  String get captureImportIntoScan =>
      'Pictures are added to this scan. PDFs become their own documents.';

  @override
  String get captureImportCancel => 'Cancel';

  @override
  String get captureImportPhotos => 'From photos';

  @override
  String get captureImportFiles => 'PDF files';

  @override
  String get vaultFailureNameTaken =>
      'A folder with this name is already there.';

  @override
  String vaultFailureTooDeep(int depth) {
    return 'Folders can go only $depth levels deep.';
  }

  @override
  String get vaultFailureIntoItself =>
      'A folder cannot go inside itself or inside a folder it holds.';

  @override
  String libraryNewFolderInside(String name) {
    return 'New folder inside $name';
  }

  @override
  String get libraryMoveFolder => 'Move folder';

  @override
  String libraryMoveFolderTitle(String name) {
    return 'Move $name';
  }

  @override
  String get libraryTopLevel => 'Top level';

  @override
  String get libraryMoveHere => 'Move here';

  @override
  String libraryShowInside(String name) {
    return 'Show folders inside $name';
  }

  @override
  String libraryFolderMoved(String name, String folder) {
    return 'Moved $name to $folder';
  }

  @override
  String libraryOpenFolder(String name) {
    return 'Open $name';
  }

  @override
  String get libraryFolderPath => 'Folder path';

  @override
  String librarySubfolderLabel(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
      zero: 'no documents',
    );
    return 'Folder $name, $_temp0';
  }

  @override
  String libraryFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String libraryDeleteFolderHoldsAll(
    String name,
    String documents,
    String folders,
  ) {
    return 'The folder $name holds $documents and $folders.';
  }

  @override
  String libraryDeleteFolderMoveUp(String parent) {
    return 'Move everything to $parent';
  }

  @override
  String get libraryDeleteFolderWithEverything =>
      'Delete with everything inside';

  @override
  String libraryCannotHoldFolder(int depth) {
    return 'Folders can go only $depth levels deep';
  }

  @override
  String get libraryCannotGoInside => 'A folder cannot go inside itself';

  @override
  String get libraryPinned => 'Pinned';

  @override
  String get libraryPinnedMark => 'Pinned';

  @override
  String libraryPinnedLabel(String label) {
    return '$label, pinned';
  }

  @override
  String get libraryPin => 'Pin to top';

  @override
  String get libraryUnpin => 'Unpin';

  @override
  String libraryPinCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return 'Pin $_temp0 to top';
  }

  @override
  String libraryUnpinCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return 'Unpin $_temp0';
  }

  @override
  String libraryPinnedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents pinned to top',
      one: 'Pinned to top',
    );
    return '$_temp0';
  }

  @override
  String libraryUnpinnedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents unpinned',
      one: 'Unpinned',
    );
    return '$_temp0';
  }

  @override
  String get documentToolPin => 'Pin to top';

  @override
  String get documentToolUnpin => 'Unpin';

  @override
  String get capturePagesAll => 'All pages';

  @override
  String get captureDeletePage => 'Delete';

  @override
  String get captureCornersWhole => 'Whole photo';

  @override
  String get captureCornersFindAgain => 'Find edges again';

  @override
  String get captureCornersSave => 'Save';

  @override
  String get captureCornersNoEdges => 'No page edges were found in this photo.';

  @override
  String get captureCornersHint =>
      'Drag a corner or an edge until the outline fits the page.';

  @override
  String get saveScanTitle => 'Save scan';

  @override
  String saveScanTile(String title, String pages) {
    return '$title, $pages';
  }

  @override
  String saveScanFolderChip(String name) {
    return 'Folder: $name';
  }

  @override
  String get saveScanFolderTitle => 'Save in';

  @override
  String saveScanLayoutChip(String layout) {
    return 'ID card: $layout';
  }

  @override
  String get saveScanLayoutTitle => 'ID card layout';

  @override
  String get saveScanLayoutSheet => 'Both sides on one sheet';

  @override
  String get saveScanLayoutSides => 'One side per page';

  @override
  String get saveScanLayoutFailed => 'The card layout could not be changed.';

  @override
  String get saveScanAddPages => 'Add pages';

  @override
  String saveScanSaveAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count documents',
      one: 'Save',
    );
    return '$_temp0';
  }

  @override
  String get saveScanDiscardTitle => 'Discard these scans?';

  @override
  String saveScanDiscardMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Discarding removes the $count documents you just scanned from this device. This can’t be undone.',
      one: 'Discarding removes the document you just scanned from this device. This can’t be undone.',
    );
    return '$_temp0';
  }

  @override
  String saveScanDiscardAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Discard $count documents',
      one: 'Discard 1 document',
    );
    return '$_temp0';
  }

  @override
  String get saveScanEachPage => 'Save each page as its own document';

  @override
  String get toolsTitle => 'Tools';

  @override
  String get toolsSearch => 'Find a tool';

  @override
  String get toolsSearchClear => 'Clear';

  @override
  String get toolsNoMatch => 'No tool has that name';

  @override
  String get toolsRecent => 'Opened lately';

  @override
  String get toolsFromDocuments => 'From my documents';

  @override
  String get toolsFromPhotos => 'From photos';

  @override
  String get toolsFromFiles => 'From files';

  @override
  String get toolWatermark => 'Watermark';

  @override
  String get toolWatermarkWords => 'mark copy purpose text across overlay';

  @override
  String get toolWatermarkAbout =>
      'Writes a line of your text across every page of the PDF you share.';

  @override
  String get toolPassword => 'Password for a PDF';

  @override
  String get toolPasswordWords => 'protect lock encrypt secure secret';

  @override
  String get toolPasswordAbout =>
      'Shares the document as a PDF that opens only with the password you set.';

  @override
  String get toolMakeSmaller => 'Make the file smaller';

  @override
  String get toolMakeSmallerWords =>
      'compress shrink reduce size megabytes email';

  @override
  String get toolMakeSmallerAbout =>
      'Shares the document as a PDF that stays under the size you choose.';

  @override
  String get toolTextFileAbout =>
      'Turns the words read from the pages into a text or Word file.';

  @override
  String get toolLongPictureAbout =>
      'Joins the pages into one tall picture for chats that show pictures better than PDFs.';

  @override
  String get toolPagesToPhotosAbout =>
      'Adds each page to your photo library as its own picture.';

  @override
  String get toolSignAbout =>
      'Puts your signature on a page, drawn here or taken from a photo.';

  @override
  String get toolEraseAbout =>
      'Paints over stains, fingers and stray marks on a page.';

  @override
  String get toolBlackOutAbout =>
      'Covers private parts with black boxes in a new copy that cannot be uncovered.';

  @override
  String get toolStampsAbout =>
      'Places a word or a date on a page and turns it as you like.';

  @override
  String get toolMergeAbout =>
      'Joins two or more documents into one, in the order you choose.';

  @override
  String get toolTakeOutPagesAbout =>
      'Makes new documents from some pages of a longer one.';

  @override
  String get toolReorderPagesAbout =>
      'Shows every page so you can drag them into a new order.';

  @override
  String get toolPrintAbout =>
      'Sends the document to a printer this phone can reach.';

  @override
  String get toolsGroupLater => 'More PDF tools';

  @override
  String get toolsGroupLaterDetail =>
      'Not in Brick Scan. These will arrive with the Brick PDF app.';

  @override
  String get toolsLaterBadge => 'Coming soon';

  @override
  String toolsLaterLabel(String name) {
    return '$name, coming soon, not available yet';
  }

  @override
  String get toolsLaterMessage =>
      'This tool is not part of Brick Scan. It will arrive with the Brick PDF app.';

  @override
  String get toolsLaterClose => 'Close';

  @override
  String get laterEditPdfText => 'Edit text in a PDF';

  @override
  String get laterEditPdfTextWords => 'change words typo rewrite';

  @override
  String get laterFillForms => 'Fill in forms';

  @override
  String get laterFillFormsWords => 'form fields boxes tick application';

  @override
  String get laterPdfToSheets => 'PDF to spreadsheet or slides';

  @override
  String get laterPdfToSheetsWords =>
      'convert excel table presentation powerpoint';

  @override
  String get laterWordToPdf => 'Word to PDF';

  @override
  String get laterWordToPdfWords => 'convert docx document office letter';

  @override
  String get laterOpenDocumentToPdf => 'OpenDocument to PDF';

  @override
  String get laterOpenDocumentToPdfWords =>
      'convert odt libreoffice openoffice writer';

  @override
  String get laterRtfToPdf => 'RTF to PDF';

  @override
  String get laterRtfToPdfWords => 'convert rich text format wordpad';

  @override
  String get laterOldWordToPdf => 'Old Word (.doc) files to PDF';

  @override
  String get laterOldWordToPdfWords => 'convert legacy 97 2003 binary';

  @override
  String get laterOfficeToPdf => 'Spreadsheets and slides to PDF';

  @override
  String get laterOfficeToPdfWords =>
      'convert excel powerpoint xlsx pptx office';

  @override
  String get laterComparePdfs => 'Compare two PDFs';

  @override
  String get laterComparePdfsWords => 'differences changes versions';

  @override
  String get laterRepairPdf => 'Repair a PDF';

  @override
  String get laterRepairPdfWords => 'fix damaged broken open';

  @override
  String get laterPageNumbers => 'Page numbers';

  @override
  String get laterPageNumbersWords => 'number count footer';

  @override
  String get laterHeadersFooters => 'Headers and footers';

  @override
  String get laterHeadersFootersWords => 'top bottom running title';

  @override
  String get laterBookmarks => 'Organise bookmarks';

  @override
  String get laterBookmarksWords => 'outline contents chapters';

  @override
  String get laterUnlockPdf => 'Unlock a PDF';

  @override
  String get laterUnlockPdfWords => 'remove password open protected';

  @override
  String get toolsGroupScan => 'Scan';

  @override
  String get toolsGroupBringIn => 'Bring in';

  @override
  String get toolsGroupConvert => 'Convert';

  @override
  String get toolsGroupEdit => 'Edit';

  @override
  String get toolsGroupUtilities => 'Utilities';

  @override
  String get toolScanPages => 'Scan pages';

  @override
  String get toolScanPagesWords => 'camera paper document photo capture';

  @override
  String get toolIdCard => 'ID card copy';

  @override
  String get toolIdCardWords => 'identity licence passport both sides';

  @override
  String get toolBook => 'Book pages';

  @override
  String get toolBookWords => 'facing spread two pages magazine';

  @override
  String get toolBusinessCard => 'Business card';

  @override
  String get toolBusinessCardWords => 'contact visiting name card';

  @override
  String get toolImportPictures => 'Import pictures';

  @override
  String get toolImportPicturesWords => 'photos gallery images files';

  @override
  String get toolImportPdfs => 'Import PDFs';

  @override
  String get toolImportPdfsWords => 'files open add';

  @override
  String get toolTextFile => 'Text or Word file';

  @override
  String get toolTextFileWords => 'convert export docx txt recognised words';

  @override
  String get toolSign => 'Sign';

  @override
  String get toolSignWords => 'signature autograph initials';

  @override
  String get toolErase => 'Erase marks';

  @override
  String get toolEraseWords => 'remove finger stain clean retouch';

  @override
  String get toolBlackOut => 'Black out';

  @override
  String get toolBlackOutWords => 'redact hide cover private';

  @override
  String get toolStamps => 'Text and date stamps';

  @override
  String get toolStampsWords => 'stamp label paid approved';

  @override
  String get toolMerge => 'Merge';

  @override
  String get toolMergeWords => 'combine join documents together';

  @override
  String get toolTakeOutPages => 'Take out pages';

  @override
  String get toolTakeOutPagesWords => 'split extract separate divide';

  @override
  String get toolReorderPages => 'Reorder pages';

  @override
  String get toolReorderPagesWords => 'arrange move sort order';

  @override
  String get toolPrint => 'Print';

  @override
  String get toolPrintWords => 'printer paper copy';

  @override
  String get toolLockApp => 'Lock the app';

  @override
  String get toolLockAppWords => 'privacy passcode face fingerprint security';

  @override
  String get toolTextToPdf => 'Text file to PDF';

  @override
  String get toolTextToPdfWords => 'convert txt notes plain words document';

  @override
  String get toolTextToPdfAbout =>
      'Sets a plain text file on A4 or Letter pages, as your region uses, and keeps it as a document you can sign, mark and share.';

  @override
  String get toolMarkdownToPdf => 'Markdown to PDF';

  @override
  String get toolMarkdownToPdfWords =>
      'convert md notes headings lists tables readme';

  @override
  String get toolMarkdownToPdfAbout =>
      'Sets a Markdown file on pages with its headings, lists, tables and code, and keeps it as a document you can sign, mark and share.';

  @override
  String get toolsChooseFile => 'Choose a file';

  @override
  String get documentsImportTextFiles => 'Text or Markdown files';

  @override
  String get textImportUntitled => 'Imported text';

  @override
  String get textImportTooLarge => 'This file is larger than 1 MB.';

  @override
  String get textImportNotText => 'This file is not plain text.';

  @override
  String get textImportEmpty => 'This file has no words in it.';

  @override
  String get textImportCharacters =>
      'This file has characters the built-in font cannot show.';

  @override
  String get textImportTooLong => 'This file would fill more than 500 pages.';

  @override
  String get textImportTable => 'A table in this file does not fit on a page.';

  @override
  String get textImportAdviceTooBig =>
      'Split it into smaller files first, then bring in each part.';

  @override
  String get textImportAdviceNotText =>
      'Save it as plain text in UTF-8 in the app that made it, then try again.';

  @override
  String get textImportAdviceEmpty => 'Check that you chose the right file.';

  @override
  String get textImportAdviceCharacters =>
      'Latin, Greek and Cyrillic letters work. Emoji and other scripts do not yet. Take them out, or bring the file in as a PDF or a picture.';

  @override
  String get textImportAdviceTable =>
      'A table can have up to 8 columns and each row has to fit on one page. Make the table smaller and try again.';

  @override
  String get toolsPickDocument => 'Choose a document';

  @override
  String get toolsPickLoading => 'Loading documents';

  @override
  String get toolsPickSearch => 'Search documents';

  @override
  String get toolsPickNoMatch => 'No document has that name';

  @override
  String get toolsPickNeedsPages => 'Needs two or more pages';

  @override
  String toolsPickRow(String title) {
    return 'Choose $title';
  }

  @override
  String toolsPickRefused(String title, String reason) {
    return '$title, cannot be chosen: $reason';
  }

  @override
  String get toolsPickPage => 'Choose a page';

  @override
  String toolsPickPageLabel(int number) {
    return 'Page $number';
  }

  @override
  String get toolLongPicture => 'One long picture';

  @override
  String get toolLongPictureWords =>
      'stitch tall join pages image chat message screenshot';

  @override
  String get longPictureTitle => 'One long picture';

  @override
  String get longPictureMaking => 'Putting the pages together';

  @override
  String longPicturePages(int chosen, int total) {
    return '$chosen of $total pages';
  }

  @override
  String get longPictureGap => 'Leave a thin gap between pages';

  @override
  String get longPictureWidth => 'Picture width';

  @override
  String get longPictureWidthStandard => 'Sharp';

  @override
  String get longPictureWidthNarrow => 'Smaller';

  @override
  String get longPictureShare => 'Share long picture';

  @override
  String get longPictureTooTall =>
      'These pages make a picture too tall for photo apps to open. Choose fewer pages or the smaller width.';

  @override
  String get longPictureBusy =>
      'This document is already being made into a long picture.';

  @override
  String get longPictureNotWritten =>
      'The picture could not be written. Free some space and try again.';

  @override
  String get toolPagesToPhotos => 'Pages to Photos';

  @override
  String get toolPagesToPhotosWords =>
      'pictures images gallery camera roll save jpeg';

  @override
  String get pagesToPhotosTitle => 'Pages to Photos';

  @override
  String pagesToPhotosMessage(String pages) {
    return 'Each page is added to Photos as its own picture, in page order. This document has $pages.';
  }

  @override
  String get pagesToPhotosWorking => 'Adding pictures to Photos';

  @override
  String pagesToPhotosSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pictures added to Photos',
      one: '1 picture added to Photos',
    );
    return '$_temp0';
  }

  @override
  String get photoSaveAction => 'Add to Photos';

  @override
  String get photoSaveExplainTitle => 'Add pictures to Photos';

  @override
  String get photoSaveExplainMessage =>
      'Brick Scan will ask for permission to add pictures to your photo library. It only adds the pictures you choose here. Pictures in Photos are no longer encrypted by Brick Scan.';

  @override
  String get photoSaveExplainContinue => 'Continue';

  @override
  String get photoSaveDenied =>
      'Brick Scan is not allowed to add to Photos. You can share the pictures instead, or allow it in the phone\'s settings.';

  @override
  String get photoSaveNotSaved => 'Not every picture could be added to Photos.';

  @override
  String librarySelectTitle(String title) {
    return 'Select $title';
  }

  @override
  String documentCardTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'ID card $dateString';
  }

  @override
  String saveScanFormatChip(String format) {
    return 'Format: $format';
  }

  @override
  String get saveScanFormatTitle => 'Keep and share as';

  @override
  String get saveScanFormatPdf => 'PDF with all pages';

  @override
  String get saveScanFormatPdfSides => 'PDF with each side as a page';

  @override
  String get saveScanFormatPictures => 'Pictures';

  @override
  String saveScanRemovePage(int number) {
    return 'Remove page $number';
  }

  @override
  String get saveScanCompare => 'Show without look';

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackRowHint =>
      'Report a problem, suggest an idea or leave a review';

  @override
  String get feedbackLead =>
      'Nothing is sent until you pick where it goes, and you see the whole message first.';

  @override
  String get feedbackKindLabel => 'Kind of feedback';

  @override
  String get feedbackKindProblem => 'Problem';

  @override
  String get feedbackKindIdea => 'Idea';

  @override
  String get feedbackKindReview => 'Review';

  @override
  String get feedbackRatingLabel => 'Your rating, if you like';

  @override
  String feedbackRatingValue(int rating, int most) {
    return '$rating of $most';
  }

  @override
  String get feedbackAreaLabel => 'What is it about?';

  @override
  String get feedbackAreaScanning => 'Scanning';

  @override
  String get feedbackAreaIdCard => 'ID card copy';

  @override
  String get feedbackAreaEditing => 'Editing and looks';

  @override
  String get feedbackAreaSign => 'Sign';

  @override
  String get feedbackAreaText => 'Text recognition';

  @override
  String get feedbackAreaExport => 'Export and share';

  @override
  String get feedbackAreaLibrary => 'Library and folders';

  @override
  String get feedbackAreaImport => 'Import';

  @override
  String get feedbackAreaTools => 'Tools';

  @override
  String get feedbackAreaSettings => 'Settings';

  @override
  String get feedbackAreaOther => 'Something else';

  @override
  String get feedbackAreaMissing => 'Choose what this is about.';

  @override
  String get feedbackDescriptionLabel => 'Description';

  @override
  String get feedbackHintProblem =>
      'What went wrong, and what were you doing just before?';

  @override
  String get feedbackHintIdea => 'What would you like the app to do?';

  @override
  String get feedbackHintReview =>
      'What works well for you, and what does not?';

  @override
  String get feedbackDescriptionMissing =>
      'Write a few words so we know what you mean.';

  @override
  String feedbackCharacters(int used, int most) {
    return '$used of $most characters';
  }

  @override
  String get feedbackExpectedLabel => 'What I expected, if you like';

  @override
  String get feedbackExpectedHint => 'What should have happened instead?';

  @override
  String get feedbackPicturesLabel => 'Pictures';

  @override
  String feedbackPicturesDetail(int most) {
    return 'Up to $most. Open one to point at something.';
  }

  @override
  String feedbackPicturesCount(int count, int most) {
    return '$count of $most';
  }

  @override
  String get feedbackAddPicture => 'Add a picture';

  @override
  String feedbackPictureLabel(int number) {
    return 'Picture $number';
  }

  @override
  String feedbackMarkPicture(int number) {
    return 'Mark up picture $number';
  }

  @override
  String feedbackRemovePicture(int number) {
    return 'Remove picture $number';
  }

  @override
  String get feedbackDeviceLabel => 'Device details';

  @override
  String get feedbackDeviceTitle => 'Include device details';

  @override
  String get feedbackDeviceOff => 'Off. Only what you wrote is sent.';

  @override
  String get feedbackDeviceOn =>
      'On. Exactly the text below is added, nothing else.';

  @override
  String get feedbackMessageHeading => 'Brick Scan feedback';

  @override
  String feedbackMessageKind(String kind) {
    return 'Kind: $kind';
  }

  @override
  String feedbackMessageArea(String area) {
    return 'About: $area';
  }

  @override
  String feedbackMessageRating(int rating, int most) {
    return 'Rating: $rating of $most';
  }

  @override
  String get feedbackMessageProblem => 'What happened:';

  @override
  String get feedbackMessageIdea => 'The idea:';

  @override
  String get feedbackMessageReview => 'The review:';

  @override
  String get feedbackMessageExpected => 'What I expected:';

  @override
  String feedbackMessagePictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pictures attached',
      one: '1 picture attached',
    );
    return '$_temp0';
  }

  @override
  String get feedbackMessageDevice => 'Device details:';

  @override
  String feedbackDeviceApp(String version, String build) {
    return 'App: $version ($build)';
  }

  @override
  String feedbackDeviceSystem(String platform, String version) {
    return 'System: $platform $version';
  }

  @override
  String feedbackDeviceLanguage(String locale) {
    return 'Language: $locale';
  }

  @override
  String feedbackDeviceTextSize(String scale) {
    return 'Text size: ${scale}x';
  }

  @override
  String feedbackSubject(String kind) {
    return 'Brick Scan feedback: $kind';
  }

  @override
  String get feedbackCheck => 'Check and send';

  @override
  String get feedbackPreviewTitle => 'This is what will be sent';

  @override
  String get feedbackPreviewClose => 'Keep editing';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSendHint =>
      'Opens the share sheet. You pick the app that sends it.';

  @override
  String feedbackContactHint(String address) {
    return 'Send it to $address';
  }

  @override
  String get feedbackIssue => 'Open an issue on the project page';

  @override
  String get feedbackIssueHint =>
      'Only the kind and a short title go in the link. The message is copied so you can paste it there. Pictures are not included.';

  @override
  String feedbackIssueTitle(String kind, String area) {
    return '$kind: $area';
  }

  @override
  String get feedbackSent => 'Thank you. Your feedback is on its way.';

  @override
  String get feedbackIssueSent => 'Message copied. Paste it into the issue.';

  @override
  String get feedbackFailureNotShared =>
      'The share sheet could not be opened. Your feedback is still here, so you can try again.';

  @override
  String get feedbackFailurePicture =>
      'A picture could not be read. Try another one.';

  @override
  String feedbackFailureFull(int most) {
    return 'You can attach up to $most pictures.';
  }

  @override
  String get feedbackFailurePage =>
      'The project page could not be opened. The message is copied, so you can paste it somewhere else.';

  @override
  String get feedbackDiscardTitle => 'Discard this feedback?';

  @override
  String get feedbackDiscardMessage => 'What you wrote has not been sent.';

  @override
  String get feedbackDiscard => 'Discard';

  @override
  String get feedbackKeepEditing => 'Keep editing';

  @override
  String get feedbackMarkTitle => 'Point at it';

  @override
  String get feedbackMarkDone => 'Done';

  @override
  String get feedbackMarkHint => 'Drag on the picture to draw.';

  @override
  String get feedbackMarkCanvas => 'Picture to mark up';

  @override
  String get feedbackMarkShapes => 'Shapes';

  @override
  String get feedbackMarkBox => 'Box';

  @override
  String get feedbackMarkArrow => 'Arrow';

  @override
  String get feedbackMarkHighlight => 'Highlighter';

  @override
  String get feedbackMarkInks => 'Colours';

  @override
  String get feedbackInkRed => 'Red';

  @override
  String get feedbackInkAmber => 'Amber';

  @override
  String get feedbackInkBlue => 'Blue';

  @override
  String get feedbackMarkUndo => 'Undo the last mark';

  @override
  String get feedbackMarkClear => 'Remove all marks';

  @override
  String feedbackMarkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marks',
      one: '1 mark',
      zero: 'No marks yet',
    );
    return '$_temp0';
  }

  @override
  String get feedbackMarkMissing => 'This picture is no longer attached.';

  @override
  String get lookWhiteboard => 'Whiteboard';

  @override
  String get toolWhiteboard => 'Whiteboard or slide';

  @override
  String get toolWhiteboardWords =>
      'board marker lecture meeting presentation projector screen glare';

  @override
  String get addPagesCamera => 'Take pictures';

  @override
  String get addPagesPictures => 'Choose pictures, added as they are';

  @override
  String libraryMoreForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'More actions for $count documents',
      one: 'More actions for 1 document',
    );
    return '$_temp0';
  }

  @override
  String get selectionGroupSend => 'Send out';

  @override
  String get selectionShareTogether => 'Share or export together';

  @override
  String get selectionPrintAll => 'Print them all';

  @override
  String get selectionPrintAllNote =>
      'One print job for each document, in the order shown.';

  @override
  String get selectionPhotos => 'Add their pages to Photos';

  @override
  String selectionPhotosNote(String pages) {
    return '$pages, each as its own picture.';
  }

  @override
  String get selectionGroupCombine => 'Combine';

  @override
  String get selectionMergeInto => 'Merge into one document';

  @override
  String selectionMergeNote(int count, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents, $pages',
      one: '1 document, $pages',
    );
    return '$_temp0';
  }

  @override
  String get selectionGroupOrganise => 'Organise';

  @override
  String printManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Print $count documents',
      one: 'Print 1 document',
    );
    return '$_temp0';
  }

  @override
  String printManyStep(int index, int count) {
    return 'Document $index of $count';
  }

  @override
  String printManySent(int sent, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$sent of $count documents sent to the printer.',
      one: '$sent of 1 document sent to the printer.',
    );
    return '$_temp0';
  }

  @override
  String printManyStopped(String title, int sent, int count) {
    return 'Stopped at $title. $sent of $count sent to the printer before it.';
  }

  @override
  String documentsToPhotosMessage(int count, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Each page of the $count documents is added to Photos as its own picture, one document after another, in page order. That is $pages.',
      one:
          'Each page is added to Photos as its own picture, in page order. That is $pages.',
    );
    return '$_temp0';
  }

  @override
  String documentsToPhotosPartly(String problem, String saved) {
    return '$problem Before that: $saved.';
  }

  @override
  String libraryDragCount(int count) {
    return '$count';
  }

  @override
  String get libraryDropNewFolder => 'Into a new folder';

  @override
  String get libraryDropReleaseNewFolder => 'Let go to name the new folder';

  @override
  String get libraryDropDelete => 'Delete';

  @override
  String get libraryDropReleaseDelete => 'Let go to delete';

  @override
  String libraryDropReleaseFolder(String name) {
    return 'Let go to move into $name';
  }

  @override
  String librarySelectUpTo(String title) {
    return 'Select everything up to $title';
  }

  @override
  String libraryMoveSelectedInto(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move the $count selected documents into $name',
      one: 'Move the selected document into $name',
    );
    return '$_temp0';
  }
}
