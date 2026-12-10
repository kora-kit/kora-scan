import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan'**
  String get appTitle;

  /// No description provided for @vaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get vaultTitle;

  /// No description provided for @vaultEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No folders yet'**
  String get vaultEmptyTitle;

  /// No description provided for @vaultEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Folders keep your scans encrypted on this device.'**
  String get vaultEmptyMessage;

  /// No description provided for @vaultNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get vaultNewFolder;

  /// No description provided for @vaultFolderNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get vaultFolderNameLabel;

  /// No description provided for @vaultCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get vaultCreate;

  /// No description provided for @vaultRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get vaultRetry;

  /// No description provided for @vaultRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get vaultRename;

  /// No description provided for @vaultRenameFolder.
  ///
  /// In en, this message translates to:
  /// **'Rename folder'**
  String get vaultRenameFolder;

  /// No description provided for @vaultSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get vaultSave;

  /// No description provided for @vaultDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get vaultDelete;

  /// No description provided for @vaultDeleteFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this folder?'**
  String get vaultDeleteFolderTitle;

  /// No description provided for @vaultDeleteFolderMessage.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed from this device. This can’t be undone.'**
  String vaultDeleteFolderMessage(String name);

  /// No description provided for @vaultDeleteFolderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete folder'**
  String get vaultDeleteFolderConfirm;

  /// No description provided for @vaultKeepFolder.
  ///
  /// In en, this message translates to:
  /// **'Keep folder'**
  String get vaultKeepFolder;

  /// No description provided for @vaultFailureInvalidName.
  ///
  /// In en, this message translates to:
  /// **'Use a name of 1 to 80 characters that is not already taken.'**
  String get vaultFailureInvalidName;

  /// No description provided for @vaultFailureLocked.
  ///
  /// In en, this message translates to:
  /// **'Your folders could not be unlocked on this device.'**
  String get vaultFailureLocked;

  /// No description provided for @vaultFailureNewerData.
  ///
  /// In en, this message translates to:
  /// **'This data was saved by a newer version of Brick Scan. Update the app to open it.'**
  String get vaultFailureNewerData;

  /// No description provided for @vaultFailureFolderNotFound.
  ///
  /// In en, this message translates to:
  /// **'This folder no longer exists.'**
  String get vaultFailureFolderNotFound;

  /// No description provided for @vaultFailureUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String vaultFailureUnexpected(String code);

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search documents and their text'**
  String get librarySearchHint;

  /// No description provided for @librarySearchIn.
  ///
  /// In en, this message translates to:
  /// **'Search in {name}'**
  String librarySearchIn(String name);

  /// No description provided for @librarySortButton.
  ///
  /// In en, this message translates to:
  /// **'Sort and view, currently {order}'**
  String librarySortButton(String order);

  /// No description provided for @libraryMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get libraryMoreOptions;

  /// No description provided for @librarySelectDocuments.
  ///
  /// In en, this message translates to:
  /// **'Select documents'**
  String get librarySelectDocuments;

  /// No description provided for @libraryRecentlyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get libraryRecentlyDeleted;

  /// No description provided for @libraryRecentlyDeletedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Recently deleted} other{Recently deleted, {count}}}'**
  String libraryRecentlyDeletedCount(int count);

  /// No description provided for @librarySettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get librarySettings;

  /// No description provided for @libraryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryAll;

  /// No description provided for @libraryNoFolder.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get libraryNoFolder;

  /// No description provided for @libraryNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get libraryNewFolder;

  /// No description provided for @libraryDocumentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No documents} =1{1 document} other{{count} documents}}'**
  String libraryDocumentCount(int count);

  /// No description provided for @libraryFolderOptions.
  ///
  /// In en, this message translates to:
  /// **'Folder options'**
  String get libraryFolderOptions;

  /// No description provided for @libraryRenameFolder.
  ///
  /// In en, this message translates to:
  /// **'Rename folder'**
  String get libraryRenameFolder;

  /// No description provided for @libraryDeleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete folder'**
  String get libraryDeleteFolder;

  /// No description provided for @libraryScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get libraryScan;

  /// No description provided for @libraryScanInto.
  ///
  /// In en, this message translates to:
  /// **'Scan into {name}'**
  String libraryScanInto(String name);

  /// No description provided for @libraryImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get libraryImport;

  /// No description provided for @libraryImportInto.
  ///
  /// In en, this message translates to:
  /// **'Import into {name}'**
  String libraryImportInto(String name);

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Scan a page or import pictures and PDFs. Everything stays encrypted on this phone.'**
  String get libraryEmptyMessage;

  /// No description provided for @libraryFolderEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty'**
  String get libraryFolderEmptyTitle;

  /// No description provided for @libraryFolderEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Scan or import straight into it.'**
  String get libraryFolderEmptyMessage;

  /// No description provided for @libraryNoFolderEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Every document is in a folder'**
  String get libraryNoFolderEmptyTitle;

  /// No description provided for @libraryPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String libraryPages(int count);

  /// No description provided for @libraryChanged.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String libraryChanged(DateTime date);

  /// No description provided for @libraryRowLabel.
  ///
  /// In en, this message translates to:
  /// **'{title}, {pages}, changed {date}'**
  String libraryRowLabel(String title, String pages, DateTime date);

  /// No description provided for @libraryMonth.
  ///
  /// In en, this message translates to:
  /// **'{month}'**
  String libraryMonth(DateTime month);

  /// No description provided for @libraryNewMark.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get libraryNewMark;

  /// No description provided for @libraryMoreFor.
  ///
  /// In en, this message translates to:
  /// **'More actions for {title}'**
  String libraryMoreFor(String title);

  /// No description provided for @libraryThumbnailMissing.
  ///
  /// In en, this message translates to:
  /// **'No preview'**
  String get libraryThumbnailMissing;

  /// No description provided for @libraryLoading.
  ///
  /// In en, this message translates to:
  /// **'Opening your library'**
  String get libraryLoading;

  /// No description provided for @libraryOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get libraryOpen;

  /// No description provided for @libraryShareExport.
  ///
  /// In en, this message translates to:
  /// **'Share or export'**
  String get libraryShareExport;

  /// No description provided for @librarySign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get librarySign;

  /// No description provided for @libraryMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge with others'**
  String get libraryMerge;

  /// No description provided for @librarySplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get librarySplit;

  /// No description provided for @librarySplitNeedsPages.
  ///
  /// In en, this message translates to:
  /// **'Needs more than one page'**
  String get librarySplitNeedsPages;

  /// No description provided for @libraryRedact.
  ///
  /// In en, this message translates to:
  /// **'Black out text'**
  String get libraryRedact;

  /// No description provided for @libraryStamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get libraryStamps;

  /// No description provided for @libraryWatermark.
  ///
  /// In en, this message translates to:
  /// **'Watermark'**
  String get libraryWatermark;

  /// No description provided for @libraryPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get libraryPrint;

  /// No description provided for @libraryRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get libraryRename;

  /// No description provided for @libraryMove.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get libraryMove;

  /// No description provided for @librarySelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get librarySelect;

  /// No description provided for @libraryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get libraryDelete;

  /// No description provided for @libraryGroupShare.
  ///
  /// In en, this message translates to:
  /// **'Share and sign'**
  String get libraryGroupShare;

  /// No description provided for @libraryGroupPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF tools'**
  String get libraryGroupPdf;

  /// No description provided for @libraryGroupDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get libraryGroupDocument;

  /// No description provided for @libraryMenuSummary.
  ///
  /// In en, this message translates to:
  /// **'{pages} · {folder}'**
  String libraryMenuSummary(String pages, String folder);

  /// No description provided for @libraryCancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get libraryCancelSelection;

  /// No description provided for @librarySelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Choose documents} =1{1 selected} other{{count} selected}}'**
  String librarySelectedCount(int count);

  /// No description provided for @librarySelectedHidden.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected in other folders} other{{count} selected in other folders}}'**
  String librarySelectedHidden(int count);

  /// No description provided for @librarySelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get librarySelectAll;

  /// No description provided for @librarySelectNone.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get librarySelectNone;

  /// No description provided for @libraryMoveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Move 1 document} other{Move {count} documents}}'**
  String libraryMoveCount(int count);

  /// No description provided for @libraryMergeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Merge 1 document} other{Merge {count} documents}}'**
  String libraryMergeCount(int count);

  /// No description provided for @libraryShareCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Share 1 document} other{Share {count} documents}}'**
  String libraryShareCount(int count);

  /// No description provided for @libraryDeleteCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 document} other{Delete {count} documents}}'**
  String libraryDeleteCount(int count);

  /// No description provided for @libraryMergeNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'Choose at least two documents to merge.'**
  String get libraryMergeNeedsTwo;

  /// No description provided for @libraryActionMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get libraryActionMove;

  /// No description provided for @libraryActionMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get libraryActionMerge;

  /// No description provided for @libraryActionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get libraryActionShare;

  /// No description provided for @libraryActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get libraryActionDelete;

  /// No description provided for @libraryActionMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get libraryActionMore;

  /// No description provided for @librarySelected.
  ///
  /// In en, this message translates to:
  /// **'{title}, selected'**
  String librarySelected(String title);

  /// No description provided for @libraryNotSelected.
  ///
  /// In en, this message translates to:
  /// **'{title}, not selected'**
  String libraryNotSelected(String title);

  /// No description provided for @librarySortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort and view'**
  String get librarySortTitle;

  /// No description provided for @libraryOrderGroup.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get libraryOrderGroup;

  /// No description provided for @libraryViewGroup.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get libraryViewGroup;

  /// No description provided for @libraryOrderChanged.
  ///
  /// In en, this message translates to:
  /// **'Date changed'**
  String get libraryOrderChanged;

  /// No description provided for @libraryOrderCreated.
  ///
  /// In en, this message translates to:
  /// **'Date created'**
  String get libraryOrderCreated;

  /// No description provided for @libraryOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get libraryOrderTitle;

  /// No description provided for @libraryNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get libraryNewestFirst;

  /// No description provided for @libraryOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get libraryOldestFirst;

  /// No description provided for @libraryAToZ.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get libraryAToZ;

  /// No description provided for @libraryZToA.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get libraryZToA;

  /// No description provided for @libraryList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get libraryList;

  /// No description provided for @libraryGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get libraryGrid;

  /// No description provided for @libraryMonthHeaders.
  ///
  /// In en, this message translates to:
  /// **'Group by month'**
  String get libraryMonthHeaders;

  /// No description provided for @libraryMonthHeadersHint.
  ///
  /// In en, this message translates to:
  /// **'Only while ordering by date'**
  String get libraryMonthHeadersHint;

  /// No description provided for @libraryFolderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get libraryFolderName;

  /// No description provided for @libraryCreateFolder.
  ///
  /// In en, this message translates to:
  /// **'Create folder'**
  String get libraryCreateFolder;

  /// No description provided for @librarySaveName.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get librarySaveName;

  /// No description provided for @libraryCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get libraryCancel;

  /// No description provided for @libraryNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a name for the folder.'**
  String get libraryNameEmpty;

  /// No description provided for @libraryNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most {max} characters.'**
  String libraryNameTooLong(int max);

  /// No description provided for @libraryNameTaken.
  ///
  /// In en, this message translates to:
  /// **'A folder with this name already exists.'**
  String get libraryNameTaken;

  /// No description provided for @libraryFolderCreated.
  ///
  /// In en, this message translates to:
  /// **'Folder {name} created'**
  String libraryFolderCreated(String name);

  /// No description provided for @libraryFolderRenamed.
  ///
  /// In en, this message translates to:
  /// **'Folder renamed to {name}'**
  String libraryFolderRenamed(String name);

  /// No description provided for @libraryMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Move 1 document} other{Move {count} documents}}'**
  String libraryMoveTitle(int count);

  /// No description provided for @libraryCurrentFolder.
  ///
  /// In en, this message translates to:
  /// **'Current folder'**
  String get libraryCurrentFolder;

  /// No description provided for @libraryMoveNewFolder.
  ///
  /// In en, this message translates to:
  /// **'Move into a new folder'**
  String get libraryMoveNewFolder;

  /// No description provided for @libraryMoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved to {folder}} other{{count} documents moved to {folder}}}'**
  String libraryMoved(int count, String folder);

  /// No description provided for @libraryDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved to Recently deleted} other{{count} documents moved to Recently deleted}}'**
  String libraryDeleted(int count);

  /// No description provided for @libraryUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get libraryUndo;

  /// No description provided for @libraryUndone.
  ///
  /// In en, this message translates to:
  /// **'Put back as it was'**
  String get libraryUndone;

  /// No description provided for @libraryUndoMove.
  ///
  /// In en, this message translates to:
  /// **'Undo move'**
  String get libraryUndoMove;

  /// No description provided for @libraryUndoDelete.
  ///
  /// In en, this message translates to:
  /// **'Undo delete'**
  String get libraryUndoDelete;

  /// No description provided for @libraryFailureDocumentMissing.
  ///
  /// In en, this message translates to:
  /// **'A document is no longer here, so nothing was changed.'**
  String get libraryFailureDocumentMissing;

  /// No description provided for @libraryFailureFolderMissing.
  ///
  /// In en, this message translates to:
  /// **'That folder no longer exists, so nothing was moved.'**
  String get libraryFailureFolderMissing;

  /// No description provided for @libraryFailureUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}). Nothing was changed.'**
  String libraryFailureUnexpected(String code);

  /// No description provided for @libraryDeleteOneTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {title}?'**
  String libraryDeleteOneTitle(String title);

  /// No description provided for @libraryDeleteManyTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 document?} other{Delete {count} documents?}}'**
  String libraryDeleteManyTitle(int count);

  /// No description provided for @libraryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{It moves to Recently deleted for {days} days.} other{They move to Recently deleted for {days} days.}}'**
  String libraryDeleteMessage(int count, int days);

  /// No description provided for @libraryDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get libraryDeleteConfirm;

  /// No description provided for @libraryDeleteFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the folder {name}?'**
  String libraryDeleteFolderTitle(String name);

  /// No description provided for @libraryDeleteFolderEmpty.
  ///
  /// In en, this message translates to:
  /// **'The folder is empty. No document is touched.'**
  String get libraryDeleteFolderEmpty;

  /// No description provided for @libraryDeleteFolderHolds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The folder {name} holds 1 document.} other{The folder {name} holds {count} documents.}}'**
  String libraryDeleteFolderHolds(int count, String name);

  /// No description provided for @libraryDeleteFolderMoveOut.
  ///
  /// In en, this message translates to:
  /// **'Move documents to No folder'**
  String get libraryDeleteFolderMoveOut;

  /// No description provided for @libraryDeleteFolderWithDocuments.
  ///
  /// In en, this message translates to:
  /// **'Delete with its documents'**
  String get libraryDeleteFolderWithDocuments;

  /// No description provided for @libraryFolderDeleted.
  ///
  /// In en, this message translates to:
  /// **'Folder {name} deleted'**
  String libraryFolderDeleted(String name);

  /// No description provided for @libraryReading.
  ///
  /// In en, this message translates to:
  /// **'Reading text, {done} of {total} pages'**
  String libraryReading(int done, int total);

  /// No description provided for @libraryUnfinished.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{An unfinished scan has 1 page} other{An unfinished scan has {count} pages}}'**
  String libraryUnfinished(int count);

  /// No description provided for @libraryUnfinishedReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get libraryUnfinishedReview;

  /// No description provided for @libraryCannotOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Your library cannot be opened'**
  String get libraryCannotOpenTitle;

  /// No description provided for @libraryCannotOpenKey.
  ///
  /// In en, this message translates to:
  /// **'Your documents cannot be unlocked on this phone right now. Nothing has been deleted. Restarting the phone may help.'**
  String get libraryCannotOpenKey;

  /// No description provided for @libraryCannotOpenNewer.
  ///
  /// In en, this message translates to:
  /// **'Your documents were saved by a newer version of Brick Scan. Update the app to open them. Nothing was changed.'**
  String get libraryCannotOpenNewer;

  /// No description provided for @libraryCannotOpenDamaged.
  ///
  /// In en, this message translates to:
  /// **'The stored documents cannot be read. Nothing was deleted. Updating the app may help.'**
  String get libraryCannotOpenDamaged;

  /// No description provided for @libraryTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get libraryTryAgain;

  /// No description provided for @libraryWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan'**
  String get libraryWelcomeTitle;

  /// No description provided for @libraryWelcomeLead.
  ///
  /// In en, this message translates to:
  /// **'Scan paper into clean documents you can search, sign and share.'**
  String get libraryWelcomeLead;

  /// No description provided for @libraryWelcomeOffline.
  ///
  /// In en, this message translates to:
  /// **'Works without the internet'**
  String get libraryWelcomeOffline;

  /// No description provided for @libraryWelcomeOfflineDetail.
  ///
  /// In en, this message translates to:
  /// **'Nothing you scan is ever sent anywhere.'**
  String get libraryWelcomeOfflineDetail;

  /// No description provided for @libraryWelcomeEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Encrypted on this phone'**
  String get libraryWelcomeEncrypted;

  /// No description provided for @libraryWelcomeEncryptedDetail.
  ///
  /// In en, this message translates to:
  /// **'Your documents are locked away in the app’s own storage.'**
  String get libraryWelcomeEncryptedDetail;

  /// No description provided for @libraryWelcomeFree.
  ///
  /// In en, this message translates to:
  /// **'No account and no adverts'**
  String get libraryWelcomeFree;

  /// No description provided for @libraryWelcomeFreeDetail.
  ///
  /// In en, this message translates to:
  /// **'Every tool is free. There is nothing to sign up for.'**
  String get libraryWelcomeFreeDetail;

  /// No description provided for @libraryWelcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Start using the app'**
  String get libraryWelcomeStart;

  /// No description provided for @libraryWelcomePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Read how your data is handled'**
  String get libraryWelcomePrivacy;

  /// No description provided for @libraryDetailPair.
  ///
  /// In en, this message translates to:
  /// **'{first} · {second}'**
  String libraryDetailPair(String first, String second);

  /// No description provided for @libraryPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get libraryPrivacyTitle;

  /// No description provided for @libraryPrivacyLead.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan keeps your documents to itself. Here is exactly what it does and does not do.'**
  String get libraryPrivacyLead;

  /// No description provided for @libraryPrivacyNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get libraryPrivacyNoNetwork;

  /// No description provided for @libraryPrivacyNoNetworkDetail.
  ///
  /// In en, this message translates to:
  /// **'The app never connects to the internet. Nothing you scan, type or read is sent anywhere.'**
  String get libraryPrivacyNoNetworkDetail;

  /// No description provided for @libraryPrivacyNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account, no tracking, no adverts'**
  String get libraryPrivacyNoAccount;

  /// No description provided for @libraryPrivacyNoAccountDetail.
  ///
  /// In en, this message translates to:
  /// **'There is no sign-in, no analytics, no crash upload and no advertising.'**
  String get libraryPrivacyNoAccountDetail;

  /// No description provided for @libraryPrivacyEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Encrypted on this phone'**
  String get libraryPrivacyEncrypted;

  /// No description provided for @libraryPrivacyEncryptedDetail.
  ///
  /// In en, this message translates to:
  /// **'Documents, pages and recognised text are stored encrypted. The key stays in this phone’s secure storage.'**
  String get libraryPrivacyEncryptedDetail;

  /// No description provided for @libraryPrivacyExport.
  ///
  /// In en, this message translates to:
  /// **'Only what you share leaves'**
  String get libraryPrivacyExport;

  /// No description provided for @libraryPrivacyExportDetail.
  ///
  /// In en, this message translates to:
  /// **'A document leaves the app only when you share, export or print it. The data archive you export is not encrypted.'**
  String get libraryPrivacyExportDetail;

  /// No description provided for @libraryPrivacyLock.
  ///
  /// In en, this message translates to:
  /// **'The app lock'**
  String get libraryPrivacyLock;

  /// No description provided for @libraryPrivacyLockDetail.
  ///
  /// In en, this message translates to:
  /// **'The app lock hides your library behind your device’s own screen lock. It does not change how documents are encrypted.'**
  String get libraryPrivacyLockDetail;

  /// No description provided for @libraryLicences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get libraryLicences;

  /// No description provided for @libraryLicencesDetail.
  ///
  /// In en, this message translates to:
  /// **'Open-source components used by the app'**
  String get libraryLicencesDetail;

  /// No description provided for @libraryAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get libraryAbout;

  /// No description provided for @librarySettingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get librarySettingsSecurity;

  /// No description provided for @librarySettingsText.
  ///
  /// In en, this message translates to:
  /// **'Text recognition'**
  String get librarySettingsText;

  /// No description provided for @librarySettingsData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get librarySettingsData;

  /// No description provided for @librarySettingsFinder.
  ///
  /// In en, this message translates to:
  /// **'Finding photos'**
  String get librarySettingsFinder;

  /// No description provided for @libraryReadAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Read text automatically'**
  String get libraryReadAutomatically;

  /// No description provided for @libraryReadAutomaticallyOn.
  ///
  /// In en, this message translates to:
  /// **'New pages are read in the background so you can search them.'**
  String get libraryReadAutomaticallyOn;

  /// No description provided for @libraryReadAutomaticallyOff.
  ///
  /// In en, this message translates to:
  /// **'Text is read only when you ask for it on a document.'**
  String get libraryReadAutomaticallyOff;

  /// No description provided for @libraryRecentlyDeletedDetail.
  ///
  /// In en, this message translates to:
  /// **'Deleted documents are kept for {days} days'**
  String libraryRecentlyDeletedDetail(int days);

  /// No description provided for @libraryPrivacyOpen.
  ///
  /// In en, this message translates to:
  /// **'How Brick Scan handles your data'**
  String get libraryPrivacyOpen;

  /// No description provided for @libraryTrashLead.
  ///
  /// In en, this message translates to:
  /// **'Documents stay here for {days} days, then they are removed for good.'**
  String libraryTrashLead(int days);

  /// No description provided for @libraryTrashRestoreSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Restore} other{Restore {count}}}'**
  String libraryTrashRestoreSelected(int count);

  /// No description provided for @libraryTrashRestored.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Document restored} other{{count} documents restored}}'**
  String libraryTrashRestored(int count);

  /// No description provided for @libraryTrashRestoredNoFolder.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Restored to No folder because its folder is gone} other{{count} restored, some to No folder because their folder is gone}}'**
  String libraryTrashRestoredNoFolder(int count);

  /// No description provided for @libraryTrashSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get libraryTrashSelect;

  /// No description provided for @libraryTrashItems.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get libraryTrashItems;

  /// No description provided for @libraryTrashSoonest.
  ///
  /// In en, this message translates to:
  /// **'Next removal'**
  String get libraryTrashSoonest;

  /// No description provided for @libraryTrashSoonestDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{1 day} other{{days} days}}'**
  String libraryTrashSoonestDays(int days);

  /// No description provided for @vaultOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get vaultOpen;

  /// No description provided for @vaultUnfiled.
  ///
  /// In en, this message translates to:
  /// **'Unfiled scans'**
  String get vaultUnfiled;

  /// No description provided for @documentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No scans here yet'**
  String get documentsEmptyTitle;

  /// No description provided for @documentsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Import photos of documents to keep them encrypted on this device.'**
  String get documentsEmptyMessage;

  /// No description provided for @documentsImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get documentsImport;

  /// No description provided for @documentDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan {date} {time}, {pages}'**
  String documentDefaultTitle(DateTime date, DateTime time, String pages);

  /// No description provided for @documentsPageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String documentsPageCount(int count);

  /// No description provided for @documentTitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get documentTitleFallback;

  /// No description provided for @documentOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get documentOptions;

  /// No description provided for @documentRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename scan'**
  String get documentRenameTitle;

  /// No description provided for @documentTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get documentTitleLabel;

  /// No description provided for @documentDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete scan'**
  String get documentDelete;

  /// No description provided for @documentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this scan?'**
  String get documentDeleteTitle;

  /// No description provided for @documentDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'“{title}” moves to Recently deleted. You can restore it there for {days} days.'**
  String documentDeleteMessage(String title, int days);

  /// No description provided for @documentKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep scan'**
  String get documentKeep;

  /// No description provided for @pageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String pageLabel(int number);

  /// No description provided for @pageLookAction.
  ///
  /// In en, this message translates to:
  /// **'Look: {look}'**
  String pageLookAction(String look);

  /// No description provided for @pageSizeAction.
  ///
  /// In en, this message translates to:
  /// **'Page size: {size}'**
  String pageSizeAction(String size);

  /// No description provided for @pageSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a page size'**
  String get pageSizeTitle;

  /// No description provided for @pageSizeScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Use this size for'**
  String get pageSizeScopeTitle;

  /// No description provided for @pageSizeThisPage.
  ///
  /// In en, this message translates to:
  /// **'This page'**
  String get pageSizeThisPage;

  /// No description provided for @pageSizeEveryPage.
  ///
  /// In en, this message translates to:
  /// **'Every page'**
  String get pageSizeEveryPage;

  /// No description provided for @pageSizeAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get pageSizeAutomatic;

  /// No description provided for @pageSizeA4.
  ///
  /// In en, this message translates to:
  /// **'A4'**
  String get pageSizeA4;

  /// No description provided for @pageSizeLetter.
  ///
  /// In en, this message translates to:
  /// **'US Letter'**
  String get pageSizeLetter;

  /// No description provided for @pageSizeIdCard.
  ///
  /// In en, this message translates to:
  /// **'ID card'**
  String get pageSizeIdCard;

  /// No description provided for @pageSizePassport.
  ///
  /// In en, this message translates to:
  /// **'Passport page'**
  String get pageSizePassport;

  /// No description provided for @facingSplitAction.
  ///
  /// In en, this message translates to:
  /// **'Split facing pages'**
  String get facingSplitAction;

  /// No description provided for @facingSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Split facing pages'**
  String get facingSplitTitle;

  /// No description provided for @facingSplitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Split into two pages'**
  String get facingSplitConfirm;

  /// No description provided for @facingSplitLine.
  ///
  /// In en, this message translates to:
  /// **'Split line'**
  String get facingSplitLine;

  /// No description provided for @facingSplitPosition.
  ///
  /// In en, this message translates to:
  /// **'{percent}% from the left'**
  String facingSplitPosition(int percent);

  /// No description provided for @facingSplitLeftFirst.
  ///
  /// In en, this message translates to:
  /// **'Left page first'**
  String get facingSplitLeftFirst;

  /// No description provided for @facingSplitRightFirst.
  ///
  /// In en, this message translates to:
  /// **'Right page first'**
  String get facingSplitRightFirst;

  /// No description provided for @facingSplitLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the page'**
  String get facingSplitLoading;

  /// No description provided for @facingSplitNoPreview.
  ///
  /// In en, this message translates to:
  /// **'The page could not be shown'**
  String get facingSplitNoPreview;

  /// No description provided for @codesAction.
  ///
  /// In en, this message translates to:
  /// **'Find codes'**
  String get codesAction;

  /// No description provided for @codesTitle.
  ///
  /// In en, this message translates to:
  /// **'Codes on this page'**
  String get codesTitle;

  /// No description provided for @codesLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking for codes'**
  String get codesLooking;

  /// No description provided for @codesNone.
  ///
  /// In en, this message translates to:
  /// **'No codes found'**
  String get codesNone;

  /// No description provided for @codesNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'No QR code could be found on this page.'**
  String get codesNoneMessage;

  /// No description provided for @codesUnreadable.
  ///
  /// In en, this message translates to:
  /// **'A code was found but could not be read'**
  String get codesUnreadable;

  /// No description provided for @codesWebAddress.
  ///
  /// In en, this message translates to:
  /// **'Web address'**
  String get codesWebAddress;

  /// No description provided for @codesText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get codesText;

  /// No description provided for @codesCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get codesCopy;

  /// No description provided for @codesShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get codesShare;

  /// No description provided for @codesOpen.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get codesOpen;

  /// No description provided for @pageRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate a quarter turn'**
  String get pageRotate;

  /// No description provided for @pageMoveEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get pageMoveEarlier;

  /// No description provided for @pageMoveLater.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get pageMoveLater;

  /// No description provided for @pageDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete page'**
  String get pageDelete;

  /// No description provided for @pageDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this page?'**
  String get pageDeleteTitle;

  /// No description provided for @pageDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Page {number} will be removed from this device. This can’t be undone.'**
  String pageDeleteMessage(int number);

  /// No description provided for @pageKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep page'**
  String get pageKeep;

  /// No description provided for @lookOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get lookOriginal;

  /// No description provided for @lookShadowFree.
  ///
  /// In en, this message translates to:
  /// **'Shadow-free'**
  String get lookShadowFree;

  /// No description provided for @lookCleanColour.
  ///
  /// In en, this message translates to:
  /// **'Clean colour'**
  String get lookCleanColour;

  /// No description provided for @lookGreyscale.
  ///
  /// In en, this message translates to:
  /// **'Greyscale'**
  String get lookGreyscale;

  /// No description provided for @lookBlackWhite.
  ///
  /// In en, this message translates to:
  /// **'Black and white'**
  String get lookBlackWhite;

  /// No description provided for @documentFailureNotFound.
  ///
  /// In en, this message translates to:
  /// **'This scan no longer exists.'**
  String get documentFailureNotFound;

  /// No description provided for @documentFailureFolderNotFound.
  ///
  /// In en, this message translates to:
  /// **'This folder no longer exists.'**
  String get documentFailureFolderNotFound;

  /// No description provided for @documentFailurePageNotFound.
  ///
  /// In en, this message translates to:
  /// **'This page no longer exists.'**
  String get documentFailurePageNotFound;

  /// No description provided for @documentFailureInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Use a title of 1 to 80 characters.'**
  String get documentFailureInvalidTitle;

  /// No description provided for @documentFailureImageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'One of the images could not be read. JPEG, PNG, WebP, GIF, BMP and TIFF pictures work. If it is a HEIC photo this phone cannot open, save it as JPEG and bring it in again.'**
  String get documentFailureImageUnreadable;

  /// No description provided for @documentFailureImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'One of the images is too large to import.'**
  String get documentFailureImageTooLarge;

  /// No description provided for @documentFailureTooManyPages.
  ///
  /// In en, this message translates to:
  /// **'A scan can hold up to 200 pages.'**
  String get documentFailureTooManyPages;

  /// No description provided for @documentFailureLastPage.
  ///
  /// In en, this message translates to:
  /// **'A scan needs at least one page. Delete the scan instead.'**
  String get documentFailureLastPage;

  /// No description provided for @documentFailureUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String documentFailureUnexpected(String code);

  /// No description provided for @documentFailureInvalidCorners.
  ///
  /// In en, this message translates to:
  /// **'These corners can’t be used for this page.'**
  String get documentFailureInvalidCorners;

  /// No description provided for @pageAdjustCorners.
  ///
  /// In en, this message translates to:
  /// **'Adjust corners'**
  String get pageAdjustCorners;

  /// No description provided for @pageAdjustFrontCorners.
  ///
  /// In en, this message translates to:
  /// **'Adjust front corners'**
  String get pageAdjustFrontCorners;

  /// No description provided for @pageAdjustBackCorners.
  ///
  /// In en, this message translates to:
  /// **'Adjust back corners'**
  String get pageAdjustBackCorners;

  /// No description provided for @cornerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Use these corners'**
  String get cornerConfirm;

  /// No description provided for @cornerResetDetected.
  ///
  /// In en, this message translates to:
  /// **'Reset to detected edges'**
  String get cornerResetDetected;

  /// No description provided for @cornerWholeImage.
  ///
  /// In en, this message translates to:
  /// **'Use the whole picture'**
  String get cornerWholeImage;

  /// No description provided for @cornerTopLeft.
  ///
  /// In en, this message translates to:
  /// **'Top left corner'**
  String get cornerTopLeft;

  /// No description provided for @cornerTopRight.
  ///
  /// In en, this message translates to:
  /// **'Top right corner'**
  String get cornerTopRight;

  /// No description provided for @cornerBottomRight.
  ///
  /// In en, this message translates to:
  /// **'Bottom right corner'**
  String get cornerBottomRight;

  /// No description provided for @cornerBottomLeft.
  ///
  /// In en, this message translates to:
  /// **'Bottom left corner'**
  String get cornerBottomLeft;

  /// No description provided for @edgeTop.
  ///
  /// In en, this message translates to:
  /// **'Top edge'**
  String get edgeTop;

  /// No description provided for @edgeRight.
  ///
  /// In en, this message translates to:
  /// **'Right edge'**
  String get edgeRight;

  /// No description provided for @edgeBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom edge'**
  String get edgeBottom;

  /// No description provided for @edgeLeft.
  ///
  /// In en, this message translates to:
  /// **'Left edge'**
  String get edgeLeft;

  /// No description provided for @cornerPosition.
  ///
  /// In en, this message translates to:
  /// **'{across}% across, {down}% down'**
  String cornerPosition(int across, int down);

  /// No description provided for @cornerMoveLeft.
  ///
  /// In en, this message translates to:
  /// **'Move left'**
  String get cornerMoveLeft;

  /// No description provided for @cornerMoveRight.
  ///
  /// In en, this message translates to:
  /// **'Move right'**
  String get cornerMoveRight;

  /// No description provided for @cornerMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get cornerMoveUp;

  /// No description provided for @cornerMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get cornerMoveDown;

  /// No description provided for @cornerMoveFarLeft.
  ///
  /// In en, this message translates to:
  /// **'Move far left'**
  String get cornerMoveFarLeft;

  /// No description provided for @cornerMoveFarRight.
  ///
  /// In en, this message translates to:
  /// **'Move far right'**
  String get cornerMoveFarRight;

  /// No description provided for @cornerMoveFarUp.
  ///
  /// In en, this message translates to:
  /// **'Move far up'**
  String get cornerMoveFarUp;

  /// No description provided for @cornerMoveFarDown.
  ///
  /// In en, this message translates to:
  /// **'Move far down'**
  String get cornerMoveFarDown;

  /// No description provided for @cornerProblemOutside.
  ///
  /// In en, this message translates to:
  /// **'A corner is outside the picture.'**
  String get cornerProblemOutside;

  /// No description provided for @cornerProblemNotConvex.
  ///
  /// In en, this message translates to:
  /// **'The corners cross over. Place them in order around the page.'**
  String get cornerProblemNotConvex;

  /// No description provided for @cornerProblemTooSmall.
  ///
  /// In en, this message translates to:
  /// **'The corners enclose too little of the picture.'**
  String get cornerProblemTooSmall;

  /// No description provided for @captureScan.
  ///
  /// In en, this message translates to:
  /// **'Scan with camera'**
  String get captureScan;

  /// No description provided for @captureScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan pages'**
  String get captureScreenTitle;

  /// No description provided for @captureIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Use the camera to scan'**
  String get captureIntroTitle;

  /// No description provided for @captureIntroMessage.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan uses the camera to photograph your pages. Pictures are stored encrypted on this device and are never uploaded. You can import images instead.'**
  String get captureIntroMessage;

  /// No description provided for @captureIntroContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to camera'**
  String get captureIntroContinue;

  /// No description provided for @captureImportInstead.
  ///
  /// In en, this message translates to:
  /// **'Import images instead'**
  String get captureImportInstead;

  /// No description provided for @captureDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'The camera is off for Brick Scan'**
  String get captureDeniedTitle;

  /// No description provided for @captureDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on camera access for Brick Scan in your device settings, or import images instead.'**
  String get captureDeniedMessage;

  /// No description provided for @captureUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'The camera can’t be used right now'**
  String get captureUnavailableTitle;

  /// No description provided for @captureUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'No camera could be opened. You can import images instead.'**
  String get captureUnavailableMessage;

  /// No description provided for @captureCardFront.
  ///
  /// In en, this message translates to:
  /// **'Take the front'**
  String get captureCardFront;

  /// No description provided for @captureCardBack.
  ///
  /// In en, this message translates to:
  /// **'Take the back'**
  String get captureCardBack;

  /// No description provided for @captureCardSkipBack.
  ///
  /// In en, this message translates to:
  /// **'Skip the back'**
  String get captureCardSkipBack;

  /// No description provided for @outlineNone.
  ///
  /// In en, this message translates to:
  /// **'No page in view'**
  String get outlineNone;

  /// No description provided for @outlineFound.
  ///
  /// In en, this message translates to:
  /// **'Page found'**
  String get outlineFound;

  /// No description provided for @outlineSteady.
  ///
  /// In en, this message translates to:
  /// **'Page steady'**
  String get outlineSteady;

  /// No description provided for @captureShutter.
  ///
  /// In en, this message translates to:
  /// **'Take picture'**
  String get captureShutter;

  /// No description provided for @captureRetakeShutter.
  ///
  /// In en, this message translates to:
  /// **'Retake page {number}'**
  String captureRetakeShutter(int number);

  /// No description provided for @captureFull.
  ///
  /// In en, this message translates to:
  /// **'A scan can hold up to 200 pages. Finish this scan to keep going.'**
  String get captureFull;

  /// No description provided for @captureRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get captureRetake;

  /// No description provided for @captureLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the pages you took?'**
  String get captureLeaveTitle;

  /// No description provided for @captureKeepAsScan.
  ///
  /// In en, this message translates to:
  /// **'Keep as a scan'**
  String get captureKeepAsScan;

  /// No description provided for @captureDiscardPages.
  ///
  /// In en, this message translates to:
  /// **'Discard pages'**
  String get captureDiscardPages;

  /// No description provided for @captureStay.
  ///
  /// In en, this message translates to:
  /// **'Keep scanning'**
  String get captureStay;

  /// No description provided for @captureFailureUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The picture could not be read. Try again.'**
  String get captureFailureUnreadable;

  /// No description provided for @captureFailureTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The picture is too large to keep.'**
  String get captureFailureTooLarge;

  /// No description provided for @captureFailureCameraStopped.
  ///
  /// In en, this message translates to:
  /// **'The camera stopped. Try again.'**
  String get captureFailureCameraStopped;

  /// No description provided for @captureFailureNotFound.
  ///
  /// In en, this message translates to:
  /// **'This page is no longer available.'**
  String get captureFailureNotFound;

  /// No description provided for @captureFailureUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String captureFailureUnexpected(String code);

  /// No description provided for @captureOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening the camera'**
  String get captureOpening;

  /// No description provided for @captureUnfinished.
  ///
  /// In en, this message translates to:
  /// **'You have an unfinished scan with {count, plural, =1{1 page} other{{count} pages}}.'**
  String captureUnfinished(int count);

  /// No description provided for @captureReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get captureReview;

  /// No description provided for @exportPaperA4.
  ///
  /// In en, this message translates to:
  /// **'A4'**
  String get exportPaperA4;

  /// No description provided for @exportPaperLetter.
  ///
  /// In en, this message translates to:
  /// **'US Letter'**
  String get exportPaperLetter;

  /// No description provided for @exportPaperFit.
  ///
  /// In en, this message translates to:
  /// **'Fit to page'**
  String get exportPaperFit;

  /// No description provided for @exportPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the PDF'**
  String get exportPreparing;

  /// No description provided for @exportPagesDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} pages'**
  String exportPagesDone(int done, int total);

  /// No description provided for @exportCancel.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get exportCancel;

  /// No description provided for @exportSizeLimit.
  ///
  /// In en, this message translates to:
  /// **'Size limit in MB (optional)'**
  String get exportSizeLimit;

  /// No description provided for @exportSizeLimitHint.
  ///
  /// In en, this message translates to:
  /// **'For example 2'**
  String get exportSizeLimitHint;

  /// No description provided for @exportSizeLimitUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Type a number of megabytes, or leave this empty.'**
  String get exportSizeLimitUnreadable;

  /// No description provided for @exportSizeLimitTooSmall.
  ///
  /// In en, this message translates to:
  /// **'The smallest limit is 0.05 MB.'**
  String get exportSizeLimitTooSmall;

  /// No description provided for @exportOverTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Over the size limit'**
  String get exportOverTargetTitle;

  /// No description provided for @exportOverTargetMessage.
  ///
  /// In en, this message translates to:
  /// **'The PDF could not be made smaller than {limit} MB and still be readable. The smallest file is {size} MB. Share it anyway?'**
  String exportOverTargetMessage(double limit, double size);

  /// No description provided for @exportOverTargetShare.
  ///
  /// In en, this message translates to:
  /// **'Share it'**
  String get exportOverTargetShare;

  /// No description provided for @exportOverTargetCancel.
  ///
  /// In en, this message translates to:
  /// **'Don\'t share'**
  String get exportOverTargetCancel;

  /// No description provided for @exportFailureTargetTooSmall.
  ///
  /// In en, this message translates to:
  /// **'That size limit is too small for any readable PDF.'**
  String get exportFailureTargetTooSmall;

  /// No description provided for @exportPasswordProtect.
  ///
  /// In en, this message translates to:
  /// **'Protect with a password'**
  String get exportPasswordProtect;

  /// No description provided for @exportPasswordOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get exportPasswordOff;

  /// No description provided for @exportPasswordOn.
  ///
  /// In en, this message translates to:
  /// **'Readers will ask for the password'**
  String get exportPasswordOn;

  /// No description provided for @exportPasswordWarning.
  ///
  /// In en, this message translates to:
  /// **'A forgotten password cannot be recovered, by you or by Brick Scan. Keep it somewhere safe.'**
  String get exportPasswordWarning;

  /// No description provided for @exportPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get exportPassword;

  /// No description provided for @exportPasswordRepeat.
  ///
  /// In en, this message translates to:
  /// **'Type the password again'**
  String get exportPasswordRepeat;

  /// No description provided for @exportPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two passwords are not the same.'**
  String get exportPasswordMismatch;

  /// No description provided for @exportPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'This password is too long.'**
  String get exportPasswordTooLong;

  /// No description provided for @exportFailureBadPassword.
  ///
  /// In en, this message translates to:
  /// **'The password could not be used. Try a different one.'**
  String get exportFailureBadPassword;

  /// No description provided for @exportWatermark.
  ///
  /// In en, this message translates to:
  /// **'Watermark text (optional)'**
  String get exportWatermark;

  /// No description provided for @exportWatermarkHint.
  ///
  /// In en, this message translates to:
  /// **'For example who this copy is for'**
  String get exportWatermarkHint;

  /// No description provided for @exportWatermarkTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the watermark to 60 characters.'**
  String get exportWatermarkTooLong;

  /// No description provided for @exportFailureWatermarkText.
  ///
  /// In en, this message translates to:
  /// **'The watermark has a character that cannot be drawn yet. Latin, Greek and Cyrillic letters work.'**
  String get exportFailureWatermarkText;

  /// No description provided for @exportFailureCancelled.
  ///
  /// In en, this message translates to:
  /// **'The export was stopped.'**
  String get exportFailureCancelled;

  /// No description provided for @exportFailureBusy.
  ///
  /// In en, this message translates to:
  /// **'This document is already being exported.'**
  String get exportFailureBusy;

  /// No description provided for @exportFailureMissing.
  ///
  /// In en, this message translates to:
  /// **'This document no longer exists.'**
  String get exportFailureMissing;

  /// No description provided for @exportFailureUnreadable.
  ///
  /// In en, this message translates to:
  /// **'A page could not be read, so nothing was exported.'**
  String get exportFailureUnreadable;

  /// No description provided for @exportFailureNotWritten.
  ///
  /// In en, this message translates to:
  /// **'The PDF could not be saved. Check that there is free space and try again.'**
  String get exportFailureNotWritten;

  /// No description provided for @exportFailureUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String exportFailureUnexpected(String code);

  /// No description provided for @exportMenu.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportMenu;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportTitle;

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Export and share'**
  String get exportAction;

  /// No description provided for @exportKindPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get exportKindPdf;

  /// No description provided for @exportKindImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get exportKindImages;

  /// No description provided for @exportFormatJpeg.
  ///
  /// In en, this message translates to:
  /// **'JPEG'**
  String get exportFormatJpeg;

  /// No description provided for @exportFormatPng.
  ///
  /// In en, this message translates to:
  /// **'PNG'**
  String get exportFormatPng;

  /// No description provided for @mergeMenu.
  ///
  /// In en, this message translates to:
  /// **'Merge with other scans'**
  String get mergeMenu;

  /// No description provided for @splitMenu.
  ///
  /// In en, this message translates to:
  /// **'Split into separate scans'**
  String get splitMenu;

  /// No description provided for @mergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge scans'**
  String get mergeTitle;

  /// No description provided for @mergeDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} (merged)'**
  String mergeDefaultTitle(String title);

  /// No description provided for @mergeAction.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get mergeAction;

  /// No description provided for @mergeOrder.
  ///
  /// In en, this message translates to:
  /// **'Position {position} in the merged scan'**
  String mergeOrder(int position);

  /// No description provided for @mergeNothingTitle.
  ///
  /// In en, this message translates to:
  /// **'No other scans here'**
  String get mergeNothingTitle;

  /// No description provided for @mergeNothingMessage.
  ///
  /// In en, this message translates to:
  /// **'Merging works with scans in the same folder. Move a scan here first.'**
  String get mergeNothingMessage;

  /// No description provided for @splitTitle.
  ///
  /// In en, this message translates to:
  /// **'Split scan'**
  String get splitTitle;

  /// No description provided for @splitRangesLabel.
  ///
  /// In en, this message translates to:
  /// **'Pages for each new scan'**
  String get splitRangesLabel;

  /// No description provided for @splitRangesHint.
  ///
  /// In en, this message translates to:
  /// **'For example 1-2, 3-{count}'**
  String splitRangesHint(int count);

  /// No description provided for @splitAction.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get splitAction;

  /// No description provided for @splitPartTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} ({number})'**
  String splitPartTitle(String title, int number);

  /// No description provided for @combineWorking.
  ///
  /// In en, this message translates to:
  /// **'Copying pages'**
  String get combineWorking;

  /// No description provided for @combineCancelled.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Nothing was created.'**
  String get combineCancelled;

  /// No description provided for @combineDocumentMissing.
  ///
  /// In en, this message translates to:
  /// **'One of these scans no longer exists.'**
  String get combineDocumentMissing;

  /// No description provided for @combinePageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'A page could not be read, so nothing was created.'**
  String get combinePageUnreadable;

  /// No description provided for @combineTooManyPages.
  ///
  /// In en, this message translates to:
  /// **'A scan can hold up to 200 pages.'**
  String get combineTooManyPages;

  /// No description provided for @combineInvalidRange.
  ///
  /// In en, this message translates to:
  /// **'Use page numbers and ranges such as 1-3, 5 within this scan.'**
  String get combineInvalidRange;

  /// No description provided for @combineInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Titles must be between 1 and 80 characters.'**
  String get combineInvalidTitle;

  /// No description provided for @combineUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}). Nothing was created.'**
  String combineUnexpected(String code);

  /// No description provided for @printMenu.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printMenu;

  /// No description provided for @printTitle.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printTitle;

  /// No description provided for @printPreparing.
  ///
  /// In en, this message translates to:
  /// **'Getting the pages ready to print'**
  String get printPreparing;

  /// No description provided for @printPageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'A page could not be read, so nothing was sent to print.'**
  String get printPageUnreadable;

  /// No description provided for @printNotPrepared.
  ///
  /// In en, this message translates to:
  /// **'The pages could not be prepared. Check that there is free space and try again.'**
  String get printNotPrepared;

  /// No description provided for @printUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Printing is not available on this device.'**
  String get printUnavailable;

  /// No description provided for @printClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get printClose;

  /// No description provided for @redactMenu.
  ///
  /// In en, this message translates to:
  /// **'Redact'**
  String get redactMenu;

  /// No description provided for @redactTitle.
  ///
  /// In en, this message translates to:
  /// **'Redact'**
  String get redactTitle;

  /// No description provided for @redactWorking.
  ///
  /// In en, this message translates to:
  /// **'Making the redacted copy'**
  String get redactWorking;

  /// No description provided for @redactNotice.
  ///
  /// In en, this message translates to:
  /// **'Drag over what you want to hide. The new copy is solid black there and nothing under it can be recovered.'**
  String get redactNotice;

  /// No description provided for @redactedTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} (redacted)'**
  String redactedTitle(String title);

  /// No description provided for @redactAdd.
  ///
  /// In en, this message translates to:
  /// **'Add box'**
  String get redactAdd;

  /// No description provided for @redactRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove box'**
  String get redactRemove;

  /// No description provided for @redactSave.
  ///
  /// In en, this message translates to:
  /// **'Save redacted copy'**
  String get redactSave;

  /// No description provided for @redactBoxLabel.
  ///
  /// In en, this message translates to:
  /// **'Hidden area'**
  String get redactBoxLabel;

  /// No description provided for @redactPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page. Drag to hide an area.'**
  String get redactPageLabel;

  /// No description provided for @redactWider.
  ///
  /// In en, this message translates to:
  /// **'Make wider'**
  String get redactWider;

  /// No description provided for @redactNarrower.
  ///
  /// In en, this message translates to:
  /// **'Make narrower'**
  String get redactNarrower;

  /// No description provided for @redactTaller.
  ///
  /// In en, this message translates to:
  /// **'Make taller'**
  String get redactTaller;

  /// No description provided for @redactShorter.
  ///
  /// In en, this message translates to:
  /// **'Make shorter'**
  String get redactShorter;

  /// No description provided for @redactNothingBoxed.
  ///
  /// In en, this message translates to:
  /// **'Mark at least one area to hide.'**
  String get redactNothingBoxed;

  /// No description provided for @redactBoxOutOfPage.
  ///
  /// In en, this message translates to:
  /// **'Keep every box inside the page.'**
  String get redactBoxOutOfPage;

  /// No description provided for @redactBoxTooSmall.
  ///
  /// In en, this message translates to:
  /// **'A box is too small. Make it larger or remove it.'**
  String get redactBoxTooSmall;

  /// No description provided for @redactDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Redacted copy saved'**
  String get redactDoneTitle;

  /// No description provided for @redactDoneMessage.
  ///
  /// In en, this message translates to:
  /// **'The original still shows everything you hid. Delete the original? It stays in Recently deleted for {days} days.'**
  String redactDoneMessage(int days);

  /// No description provided for @redactDeleteSource.
  ///
  /// In en, this message translates to:
  /// **'Delete the original'**
  String get redactDeleteSource;

  /// No description provided for @redactKeepSource.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get redactKeepSource;

  /// No description provided for @signMenu.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get signMenu;

  /// No description provided for @signTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get signTitle;

  /// No description provided for @signLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the page'**
  String get signLoading;

  /// No description provided for @signWorking.
  ///
  /// In en, this message translates to:
  /// **'Making the signed copy'**
  String get signWorking;

  /// No description provided for @signDrawnNotice.
  ///
  /// In en, this message translates to:
  /// **'This adds a drawing of your signature to a new copy. It is not a certified digital signature.'**
  String get signDrawnNotice;

  /// No description provided for @signedTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} (signed)'**
  String signedTitle(String title);

  /// No description provided for @signPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String signPageOf(int page, int count);

  /// No description provided for @signPreviousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get signPreviousPage;

  /// No description provided for @signNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get signNextPage;

  /// No description provided for @signAdd.
  ///
  /// In en, this message translates to:
  /// **'Add signature'**
  String get signAdd;

  /// No description provided for @signSave.
  ///
  /// In en, this message translates to:
  /// **'Save signed copy'**
  String get signSave;

  /// No description provided for @signMoveLeft.
  ///
  /// In en, this message translates to:
  /// **'Move left'**
  String get signMoveLeft;

  /// No description provided for @signMoveRight.
  ///
  /// In en, this message translates to:
  /// **'Move right'**
  String get signMoveRight;

  /// No description provided for @signMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get signMoveUp;

  /// No description provided for @signMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get signMoveDown;

  /// No description provided for @signLarger.
  ///
  /// In en, this message translates to:
  /// **'Make larger'**
  String get signLarger;

  /// No description provided for @signSmaller.
  ///
  /// In en, this message translates to:
  /// **'Make smaller'**
  String get signSmaller;

  /// No description provided for @signaturePickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a signature'**
  String get signaturePickTitle;

  /// No description provided for @signatureSavedHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a signature to use it. Press and hold to delete it.'**
  String get signatureSavedHint;

  /// No description provided for @signatureSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved signature'**
  String get signatureSavedLabel;

  /// No description provided for @signatureDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw a new signature'**
  String get signatureDraw;

  /// No description provided for @signatureDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this signature?'**
  String get signatureDeleteTitle;

  /// No description provided for @signatureDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'It will no longer be offered. Copies you already signed keep it.'**
  String get signatureDeleteMessage;

  /// No description provided for @signatureDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get signatureDelete;

  /// No description provided for @signaturePadLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature drawing area'**
  String get signaturePadLabel;

  /// No description provided for @signaturePadClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get signaturePadClear;

  /// No description provided for @signaturePadBaseline.
  ///
  /// In en, this message translates to:
  /// **'Sign above the line'**
  String get signaturePadBaseline;

  /// No description provided for @signaturePadCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get signaturePadCancel;

  /// No description provided for @signaturePadUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo last stroke'**
  String get signaturePadUndo;

  /// No description provided for @signaturePadKeep.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get signaturePadKeep;

  /// No description provided for @signaturePadOnce.
  ///
  /// In en, this message translates to:
  /// **'Use once'**
  String get signaturePadOnce;

  /// No description provided for @signaturePadWeightFine.
  ///
  /// In en, this message translates to:
  /// **'Fine'**
  String get signaturePadWeightFine;

  /// No description provided for @signaturePadWeightMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get signaturePadWeightMedium;

  /// No description provided for @signaturePadWeightBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get signaturePadWeightBold;

  /// No description provided for @signatureInkBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get signatureInkBlack;

  /// No description provided for @signatureInkBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get signatureInkBlue;

  /// No description provided for @signatureFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'From a photo'**
  String get signatureFromPhoto;

  /// No description provided for @signaturePhotoSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Signature from a photo'**
  String get signaturePhotoSourceTitle;

  /// No description provided for @signaturePhotoSourceMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign on plain paper with a dark pen. The paper is removed and only the ink is kept.'**
  String get signaturePhotoSourceMessage;

  /// No description provided for @signaturePhotoTake.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get signaturePhotoTake;

  /// No description provided for @signaturePhotoChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose an image'**
  String get signaturePhotoChoose;

  /// No description provided for @signaturePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Signature from a photo'**
  String get signaturePhotoTitle;

  /// No description provided for @signaturePhotoIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Photograph your signature'**
  String get signaturePhotoIntroTitle;

  /// No description provided for @signaturePhotoIntroMessage.
  ///
  /// In en, this message translates to:
  /// **'The camera is used only to take this picture. It stays on this device.'**
  String get signaturePhotoIntroMessage;

  /// No description provided for @signaturePhotoIntroContinue.
  ///
  /// In en, this message translates to:
  /// **'Open the camera'**
  String get signaturePhotoIntroContinue;

  /// No description provided for @signaturePhotoOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening the camera'**
  String get signaturePhotoOpening;

  /// No description provided for @signaturePhotoDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'The camera is not allowed'**
  String get signaturePhotoDeniedTitle;

  /// No description provided for @signaturePhotoDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Allow the camera in the system settings, or choose an image you already have.'**
  String get signaturePhotoDeniedMessage;

  /// No description provided for @signaturePhotoUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'No camera to use'**
  String get signaturePhotoUnavailableTitle;

  /// No description provided for @signaturePhotoUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose an image you already have instead.'**
  String get signaturePhotoUnavailableMessage;

  /// No description provided for @signaturePhotoTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get signaturePhotoTryAgain;

  /// No description provided for @signaturePhotoAim.
  ///
  /// In en, this message translates to:
  /// **'Fill the frame with your signature'**
  String get signaturePhotoAim;

  /// No description provided for @signaturePhotoShutter.
  ///
  /// In en, this message translates to:
  /// **'Take the photo'**
  String get signaturePhotoShutter;

  /// No description provided for @signaturePhotoShotFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be taken. Try again.'**
  String get signaturePhotoShotFailed;

  /// No description provided for @signaturePhotoNothingChosen.
  ///
  /// In en, this message translates to:
  /// **'No image was chosen.'**
  String get signaturePhotoNothingChosen;

  /// No description provided for @signaturePhotoLifting.
  ///
  /// In en, this message translates to:
  /// **'Finding your signature'**
  String get signaturePhotoLifting;

  /// No description provided for @signaturePhotoPreview.
  ///
  /// In en, this message translates to:
  /// **'Your signature without the paper'**
  String get signaturePhotoPreview;

  /// No description provided for @signaturePhotoStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get signaturePhotoStrength;

  /// No description provided for @signaturePhotoStrengthLabel.
  ///
  /// In en, this message translates to:
  /// **'How much faint ink is kept'**
  String get signaturePhotoStrengthLabel;

  /// No description provided for @signaturePhotoStrengthValue.
  ///
  /// In en, this message translates to:
  /// **'{percent} percent'**
  String signaturePhotoStrengthValue(int percent);

  /// No description provided for @signaturePhotoCropHint.
  ///
  /// In en, this message translates to:
  /// **'Drag an edge inwards to trim it.'**
  String get signaturePhotoCropHint;

  /// No description provided for @signaturePhotoCropLeft.
  ///
  /// In en, this message translates to:
  /// **'Trim the left edge'**
  String get signaturePhotoCropLeft;

  /// No description provided for @signaturePhotoCropTop.
  ///
  /// In en, this message translates to:
  /// **'Trim the top edge'**
  String get signaturePhotoCropTop;

  /// No description provided for @signaturePhotoCropRight.
  ///
  /// In en, this message translates to:
  /// **'Trim the right edge'**
  String get signaturePhotoCropRight;

  /// No description provided for @signaturePhotoCropBottom.
  ///
  /// In en, this message translates to:
  /// **'Trim the bottom edge'**
  String get signaturePhotoCropBottom;

  /// No description provided for @signaturePhotoCropReset.
  ///
  /// In en, this message translates to:
  /// **'Undo trimming'**
  String get signaturePhotoCropReset;

  /// No description provided for @signaturePhotoRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get signaturePhotoRetake;

  /// No description provided for @signaturePhotoChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get signaturePhotoChooseAnother;

  /// No description provided for @signaturePhotoSave.
  ///
  /// In en, this message translates to:
  /// **'Save signature'**
  String get signaturePhotoSave;

  /// No description provided for @signNoInk.
  ///
  /// In en, this message translates to:
  /// **'No pen strokes were found. Use a darker pen on plain paper, move closer, or raise the strength.'**
  String get signNoInk;

  /// No description provided for @signPhotoUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This image could not be read. JPEG, PNG, WebP, GIF, BMP and TIFF pictures work. If it is a HEIC photo this phone cannot open, save it as JPEG and choose it again.'**
  String get signPhotoUnreadable;

  /// No description provided for @signPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This image is too large to use.'**
  String get signPhotoTooLarge;

  /// No description provided for @stampAdd.
  ///
  /// In en, this message translates to:
  /// **'Add text'**
  String get stampAdd;

  /// No description provided for @stampTitle.
  ///
  /// In en, this message translates to:
  /// **'Add text'**
  String get stampTitle;

  /// No description provided for @stampText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get stampText;

  /// No description provided for @stampHint.
  ///
  /// In en, this message translates to:
  /// **'For example Paid, your initials or a date'**
  String get stampHint;

  /// No description provided for @stampToday.
  ///
  /// In en, this message translates to:
  /// **'Use today\'s date'**
  String get stampToday;

  /// No description provided for @stampPlace.
  ///
  /// In en, this message translates to:
  /// **'Place on the page'**
  String get stampPlace;

  /// No description provided for @signTextTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the text to 100 characters, and not empty.'**
  String get signTextTooLong;

  /// No description provided for @signTextUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The text has a character that cannot be drawn yet. Latin, Greek and Cyrillic letters work.'**
  String get signTextUnsupported;

  /// No description provided for @signRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get signRemove;

  /// No description provided for @signPlacementLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature or text on the page'**
  String get signPlacementLabel;

  /// No description provided for @signCancelled.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Nothing was created.'**
  String get signCancelled;

  /// No description provided for @signEmptyDrawing.
  ///
  /// In en, this message translates to:
  /// **'Draw your signature first.'**
  String get signEmptyDrawing;

  /// No description provided for @signSignatureMissing.
  ///
  /// In en, this message translates to:
  /// **'That signature was deleted. Choose another.'**
  String get signSignatureMissing;

  /// No description provided for @signOutOfBounds.
  ///
  /// In en, this message translates to:
  /// **'Keep the signature inside the page.'**
  String get signOutOfBounds;

  /// No description provided for @signDocumentMissing.
  ///
  /// In en, this message translates to:
  /// **'This scan or page no longer exists.'**
  String get signDocumentMissing;

  /// No description provided for @signPageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'A page could not be read, so nothing was created.'**
  String get signPageUnreadable;

  /// No description provided for @signUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}). Nothing was created.'**
  String signUnexpected(String code);

  /// No description provided for @trashTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get trashTitle;

  /// No description provided for @trashOpen.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get trashOpen;

  /// No description provided for @trashEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing recently deleted'**
  String get trashEmptyTitle;

  /// No description provided for @trashEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Deleted scans stay here for {days} days, then they are removed for good.'**
  String trashEmptyMessage(int days);

  /// No description provided for @trashDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Removed today} =1{1 day left} other{{count} days left}}'**
  String trashDaysLeft(int count);

  /// No description provided for @trashRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get trashRestore;

  /// No description provided for @trashRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get trashRemove;

  /// No description provided for @trashRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete for good?'**
  String get trashRemoveTitle;

  /// No description provided for @trashRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'“{title}” and all its pages will be removed from this device. This can’t be undone.'**
  String trashRemoveMessage(String title);

  /// No description provided for @trashEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Empty Recently deleted'**
  String get trashEmptyAction;

  /// No description provided for @trashEmptyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty Recently deleted?'**
  String get trashEmptyConfirmTitle;

  /// No description provided for @trashEmptyConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Every scan here will be removed from this device. This can’t be undone.'**
  String get trashEmptyConfirmMessage;

  /// No description provided for @trashEmptyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get trashEmptyConfirm;

  /// No description provided for @trashKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get trashKeep;

  /// No description provided for @trashRestoredUnfiled.
  ///
  /// In en, this message translates to:
  /// **'“{title}” is back in Unfiled scans because its folder no longer exists.'**
  String trashRestoredUnfiled(String title);

  /// No description provided for @trashFailureNotFound.
  ///
  /// In en, this message translates to:
  /// **'That scan is no longer in Recently deleted.'**
  String get trashFailureNotFound;

  /// No description provided for @trashFailureUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String trashFailureUnexpected(String code);

  /// No description provided for @trashRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get trashRetry;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsOpen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsOpen;

  /// No description provided for @archiveExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get archiveExportTitle;

  /// No description provided for @archiveExportHint.
  ///
  /// In en, this message translates to:
  /// **'Every scan, saved signature and folder in one open ZIP file.'**
  String get archiveExportHint;

  /// No description provided for @archiveImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get archiveImportTitle;

  /// No description provided for @archiveImportHint.
  ///
  /// In en, this message translates to:
  /// **'Add scans from a Brick Scan archive. Nothing here is replaced.'**
  String get archiveImportHint;

  /// No description provided for @archiveNotEncrypted.
  ///
  /// In en, this message translates to:
  /// **'The archive is not encrypted. Anyone who has the file can open your scans.'**
  String get archiveNotEncrypted;

  /// No description provided for @archiveEverything.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get archiveEverything;

  /// No description provided for @archiveChooseFolders.
  ///
  /// In en, this message translates to:
  /// **'Choose folders'**
  String get archiveChooseFolders;

  /// No description provided for @archiveExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get archiveExportAction;

  /// No description provided for @archiveFileName.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan {date}'**
  String archiveFileName(DateTime date);

  /// No description provided for @archiveExporting.
  ///
  /// In en, this message translates to:
  /// **'Writing the archive'**
  String get archiveExporting;

  /// No description provided for @archiveImporting.
  ///
  /// In en, this message translates to:
  /// **'Adding scans'**
  String get archiveImporting;

  /// No description provided for @archiveStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get archiveStop;

  /// No description provided for @archiveReviewMessage.
  ///
  /// In en, this message translates to:
  /// **'{documents, plural, =1{1 scan} other{{documents} scans}} with {pages, plural, =1{1 page} other{{pages} pages}} in {folders, plural, =0{no folders} =1{1 folder} other{{folders} folders}}, made {created} by {writer}.'**
  String archiveReviewMessage(
    int documents,
    int pages,
    int folders,
    DateTime created,
    String writer,
  );

  /// No description provided for @archiveImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get archiveImportAction;

  /// No description provided for @archiveNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get archiveNotNow;

  /// No description provided for @archiveExported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{The archive is ready, with no scans in it.} =1{The archive with 1 scan is ready.} other{The archive with {count} scans is ready.}}'**
  String archiveExported(int count);

  /// No description provided for @archiveImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 scan was added.} other{{count} scans were added.}} {refused, plural, =0{} =1{1 item could not be read.} other{{refused} items could not be read.}}'**
  String archiveImported(int count, int refused);

  /// No description provided for @archiveDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get archiveDone;

  /// No description provided for @archiveCancelled.
  ///
  /// In en, this message translates to:
  /// **'Stopped.'**
  String get archiveCancelled;

  /// No description provided for @archiveNotRecognised.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Brick Scan archive.'**
  String get archiveNotRecognised;

  /// No description provided for @archiveNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This archive was made by a newer version of Brick Scan. Update the app to import it.'**
  String get archiveNewerVersion;

  /// No description provided for @archiveDamaged.
  ///
  /// In en, this message translates to:
  /// **'This archive is damaged, so nothing was imported.'**
  String get archiveDamaged;

  /// No description provided for @archiveNotWritten.
  ///
  /// In en, this message translates to:
  /// **'The archive could not be written. Check the free space and try again.'**
  String get archiveNotWritten;

  /// No description provided for @archiveFolderMissing.
  ///
  /// In en, this message translates to:
  /// **'One of the chosen folders no longer exists.'**
  String get archiveFolderMissing;

  /// No description provided for @archiveUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String archiveUnexpected(String code);

  /// No description provided for @documentsImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from files'**
  String get documentsImportTitle;

  /// No description provided for @documentsImportImages.
  ///
  /// In en, this message translates to:
  /// **'Images, as one scan'**
  String get documentsImportImages;

  /// No description provided for @documentsImportPdfs.
  ///
  /// In en, this message translates to:
  /// **'PDF files, one scan each'**
  String get documentsImportPdfs;

  /// No description provided for @documentFailurePdfPageFixed.
  ///
  /// In en, this message translates to:
  /// **'Pages from a PDF can be turned, moved and deleted, but not cropped or recoloured.'**
  String get documentFailurePdfPageFixed;

  /// No description provided for @pdfImportUntitled.
  ///
  /// In en, this message translates to:
  /// **'Imported PDF'**
  String get pdfImportUntitled;

  /// No description provided for @pdfImportSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Import finished'**
  String get pdfImportSummaryTitle;

  /// No description provided for @pdfImportSummary.
  ///
  /// In en, this message translates to:
  /// **'{imported, plural, =0{No files were imported.} =1{1 file was imported.} other{{imported} files were imported.}} {refused, plural, =0{} =1{1 file could not be imported.} other{{refused} files could not be imported.}}'**
  String pdfImportSummary(int imported, int refused);

  /// No description provided for @pdfImportNotSupported.
  ///
  /// In en, this message translates to:
  /// **'This file is not a PDF.'**
  String get pdfImportNotSupported;

  /// No description provided for @pdfImportDamaged.
  ///
  /// In en, this message translates to:
  /// **'This PDF is damaged and could not be read.'**
  String get pdfImportDamaged;

  /// No description provided for @pdfImportProtected.
  ///
  /// In en, this message translates to:
  /// **'This PDF is protected by a password or encrypted.'**
  String get pdfImportProtected;

  /// No description provided for @pdfImportTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This PDF is larger than 200 MB.'**
  String get pdfImportTooLarge;

  /// No description provided for @pdfImportTooManyPages.
  ///
  /// In en, this message translates to:
  /// **'This PDF has more than 500 pages.'**
  String get pdfImportTooManyPages;

  /// No description provided for @pdfImportFolderMissing.
  ///
  /// In en, this message translates to:
  /// **'The folder no longer exists.'**
  String get pdfImportFolderMissing;

  /// No description provided for @pdfImportUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String pdfImportUnexpected(String code);

  /// No description provided for @incomingUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan can only take in pictures and PDF files, so nothing was added.'**
  String get incomingUnsupported;

  /// No description provided for @incomingTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That file is too big, so nothing was added. A picture can be up to 50 MB and a PDF up to 200 MB.'**
  String get incomingTooLarge;

  /// No description provided for @incomingTooMany.
  ///
  /// In en, this message translates to:
  /// **'One document holds up to {count} pages, so nothing was added. Send fewer pictures at a time.'**
  String incomingTooMany(int count);

  /// No description provided for @incomingUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The other app did not hand the file over, so nothing was added. Try sending it again.'**
  String get incomingUnreadable;

  /// No description provided for @capturePagesSoFar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String capturePagesSoFar(int count);

  /// No description provided for @documentsSection.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsSection;

  /// No description provided for @textReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the text'**
  String get textReading;

  /// No description provided for @textPagesRead.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} pages read'**
  String textPagesRead(int done, int total);

  /// No description provided for @textStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get textStop;

  /// No description provided for @textResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get textResume;

  /// No description provided for @textRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get textRetry;

  /// No description provided for @textRead.
  ///
  /// In en, this message translates to:
  /// **'Read text'**
  String get textRead;

  /// No description provided for @textDone.
  ///
  /// In en, this message translates to:
  /// **'Text read. You can search this document by its words.'**
  String get textDone;

  /// No description provided for @textWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to read the text.'**
  String get textWaiting;

  /// No description provided for @textStopped.
  ///
  /// In en, this message translates to:
  /// **'Reading stopped. {pages}.'**
  String textStopped(String pages);

  /// No description provided for @textFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page could not be read.} other{{count} pages could not be read.}}'**
  String textFailed(int count);

  /// No description provided for @textNotRead.
  ///
  /// In en, this message translates to:
  /// **'The text of this document has not been read yet.'**
  String get textNotRead;

  /// No description provided for @textFailureCancelled.
  ///
  /// In en, this message translates to:
  /// **'Reading was stopped.'**
  String get textFailureCancelled;

  /// No description provided for @textFailureBusy.
  ///
  /// In en, this message translates to:
  /// **'Another task is running. Try again when it has finished.'**
  String get textFailureBusy;

  /// No description provided for @textFailureMissing.
  ///
  /// In en, this message translates to:
  /// **'This document is no longer here.'**
  String get textFailureMissing;

  /// No description provided for @textFailureLanguage.
  ///
  /// In en, this message translates to:
  /// **'This language cannot be read yet.'**
  String get textFailureLanguage;

  /// No description provided for @textFailureUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String textFailureUnexpected(String code);

  /// No description provided for @searchOpen.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchOpen;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchField.
  ///
  /// In en, this message translates to:
  /// **'Words to find'**
  String get searchField;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'For example invoice march'**
  String get searchHint;

  /// No description provided for @searchEverywhere.
  ///
  /// In en, this message translates to:
  /// **'All folders'**
  String get searchEverywhere;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get searchResults;

  /// No description provided for @searchTitleMatch.
  ///
  /// In en, this message translates to:
  /// **'Found in the title'**
  String get searchTitleMatch;

  /// No description provided for @searchStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a document'**
  String get searchStartTitle;

  /// No description provided for @searchStartMessage.
  ///
  /// In en, this message translates to:
  /// **'Type words from a title or from the pages. Capital letters and accents do not matter.'**
  String get searchStartMessage;

  /// No description provided for @searchNothingTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get searchNothingTitle;

  /// No description provided for @searchNothingStillReading.
  ///
  /// In en, this message translates to:
  /// **'Some documents are still being read. Until then they are found by title only.'**
  String get searchNothingStillReading;

  /// No description provided for @exportKindText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get exportKindText;

  /// No description provided for @exportTextPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain text'**
  String get exportTextPlain;

  /// No description provided for @exportTextWord.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get exportTextWord;

  /// No description provided for @exportTextWithImages.
  ///
  /// In en, this message translates to:
  /// **'Put each page image above its text'**
  String get exportTextWithImages;

  /// No description provided for @exportTextPageMarker.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String exportTextPageMarker(String page);

  /// No description provided for @exportTextUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page has not been read yet and will be empty in the file.} other{{count} pages have not been read yet and will be empty in the file.}}'**
  String exportTextUnread(int count);

  /// No description provided for @textFailureNotRead.
  ///
  /// In en, this message translates to:
  /// **'The text of this document has not been read yet. Read it first, then try again.'**
  String get textFailureNotRead;

  /// No description provided for @textFailureManyPages.
  ///
  /// In en, this message translates to:
  /// **'A contact can be made from a document with one page.'**
  String get textFailureManyPages;

  /// No description provided for @textFailureContactEmpty.
  ///
  /// In en, this message translates to:
  /// **'Fill in at least a name, an organisation, a phone number or an email address.'**
  String get textFailureContactEmpty;

  /// No description provided for @textFailureNotWritten.
  ///
  /// In en, this message translates to:
  /// **'The file could not be written.'**
  String get textFailureNotWritten;

  /// No description provided for @titleIdeasLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested titles'**
  String get titleIdeasLabel;

  /// No description provided for @titleIdeaDated.
  ///
  /// In en, this message translates to:
  /// **'{heading} {date}'**
  String titleIdeaDated(String heading, DateTime date);

  /// No description provided for @contactMenu.
  ///
  /// In en, this message translates to:
  /// **'Make a contact'**
  String get contactMenu;

  /// No description provided for @contactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact from this card'**
  String get contactTitle;

  /// No description provided for @contactReading.
  ///
  /// In en, this message translates to:
  /// **'Looking for the details'**
  String get contactReading;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactName;

  /// No description provided for @contactOrganisation.
  ///
  /// In en, this message translates to:
  /// **'Organisation'**
  String get contactOrganisation;

  /// No description provided for @contactJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get contactJobTitle;

  /// No description provided for @contactPhones.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers, separated by commas'**
  String get contactPhones;

  /// No description provided for @contactEmails.
  ///
  /// In en, this message translates to:
  /// **'Email addresses, separated by commas'**
  String get contactEmails;

  /// No description provided for @contactWeb.
  ///
  /// In en, this message translates to:
  /// **'Web address'**
  String get contactWeb;

  /// No description provided for @contactAddress.
  ///
  /// In en, this message translates to:
  /// **'Postal address'**
  String get contactAddress;

  /// No description provided for @contactShare.
  ///
  /// In en, this message translates to:
  /// **'Share as a contact file'**
  String get contactShare;

  /// No description provided for @foundTitle.
  ///
  /// In en, this message translates to:
  /// **'Found: {query}'**
  String foundTitle(String query);

  /// No description provided for @foundPosition.
  ///
  /// In en, this message translates to:
  /// **'Match {match} of {total}, page {page}'**
  String foundPosition(int match, int total, int page);

  /// No description provided for @foundOnPage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match on this page} other{{count} matches on this page, match {focused} in focus}}: {text}'**
  String foundOnPage(int count, int focused, String text);

  /// No description provided for @foundPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get foundPrevious;

  /// No description provided for @foundNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get foundNext;

  /// No description provided for @foundNothingTitle.
  ///
  /// In en, this message translates to:
  /// **'No match on the pages'**
  String get foundNothingTitle;

  /// No description provided for @foundNothingMessage.
  ///
  /// In en, this message translates to:
  /// **'The words may be in the title, or in text that came with an imported PDF, which cannot be shown on the page yet.'**
  String get foundNothingMessage;

  /// No description provided for @textChipReading.
  ///
  /// In en, this message translates to:
  /// **'Reading {done} of {total}'**
  String textChipReading(int done, int total);

  /// No description provided for @textChipWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to read'**
  String get textChipWaiting;

  /// No description provided for @textChipDone.
  ///
  /// In en, this message translates to:
  /// **'Text read'**
  String get textChipDone;

  /// No description provided for @textChipStopped.
  ///
  /// In en, this message translates to:
  /// **'Reading stopped'**
  String get textChipStopped;

  /// No description provided for @textChipFailed.
  ///
  /// In en, this message translates to:
  /// **'Not all read'**
  String get textChipFailed;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan is locked'**
  String get lockTitle;

  /// No description provided for @lockMessage.
  ///
  /// In en, this message translates to:
  /// **'Unlock with your fingerprint, your face or the passcode of this device.'**
  String get lockMessage;

  /// No description provided for @lockRefused.
  ///
  /// In en, this message translates to:
  /// **'Not unlocked. Your documents are untouched. Try again when you are ready.'**
  String get lockRefused;

  /// No description provided for @lockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// No description provided for @lockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Brick Scan'**
  String get lockReason;

  /// No description provided for @lockSetting.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get lockSetting;

  /// No description provided for @lockSettingHint.
  ///
  /// In en, this message translates to:
  /// **'Ask for your fingerprint, face or device passcode before showing your documents.'**
  String get lockSettingHint;

  /// No description provided for @lockSettingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set a passcode, fingerprint or face on this device first. The app lock uses it.'**
  String get lockSettingUnavailable;

  /// No description provided for @lockDelayLabel.
  ///
  /// In en, this message translates to:
  /// **'Lock after leaving the app'**
  String get lockDelayLabel;

  /// No description provided for @lockDelayAtOnce.
  ///
  /// In en, this message translates to:
  /// **'At once'**
  String get lockDelayAtOnce;

  /// No description provided for @lockDelayMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{After 1 min} other{After {count} min}}'**
  String lockDelayMinutes(int count);

  /// No description provided for @markupAction.
  ///
  /// In en, this message translates to:
  /// **'Mark up'**
  String get markupAction;

  /// No description provided for @markupTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark up'**
  String get markupTitle;

  /// No description provided for @markupLoading.
  ///
  /// In en, this message translates to:
  /// **'Opening the page'**
  String get markupLoading;

  /// No description provided for @markupPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page to mark up'**
  String get markupPageLabel;

  /// No description provided for @markupHighlighter.
  ///
  /// In en, this message translates to:
  /// **'Highlighter'**
  String get markupHighlighter;

  /// No description provided for @markupPen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get markupPen;

  /// No description provided for @markupNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get markupNote;

  /// No description provided for @markupMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get markupMove;

  /// No description provided for @markupRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get markupRemove;

  /// No description provided for @markupToolsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tool'**
  String get markupToolsLabel;

  /// No description provided for @markupColoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get markupColoursLabel;

  /// No description provided for @markupWidthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get markupWidthsLabel;

  /// No description provided for @markupColourInk.
  ///
  /// In en, this message translates to:
  /// **'Ink'**
  String get markupColourInk;

  /// No description provided for @markupColourRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get markupColourRed;

  /// No description provided for @markupColourBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get markupColourBlue;

  /// No description provided for @markupColourGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get markupColourGreen;

  /// No description provided for @markupColourYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get markupColourYellow;

  /// No description provided for @markupColourPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get markupColourPink;

  /// No description provided for @markupWidthThin.
  ///
  /// In en, this message translates to:
  /// **'Thin'**
  String get markupWidthThin;

  /// No description provided for @markupWidthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get markupWidthMedium;

  /// No description provided for @markupWidthThick.
  ///
  /// In en, this message translates to:
  /// **'Thick'**
  String get markupWidthThick;

  /// No description provided for @markupUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get markupUndo;

  /// No description provided for @markupList.
  ///
  /// In en, this message translates to:
  /// **'Markings'**
  String get markupList;

  /// No description provided for @markupHide.
  ///
  /// In en, this message translates to:
  /// **'Hide markings'**
  String get markupHide;

  /// No description provided for @markupHideHint.
  ///
  /// In en, this message translates to:
  /// **'They stay on the page and come back when you turn this off.'**
  String get markupHideHint;

  /// No description provided for @markupHintDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw on the page with your finger.'**
  String get markupHintDraw;

  /// No description provided for @markupHintNote.
  ///
  /// In en, this message translates to:
  /// **'Tap the page where the note belongs.'**
  String get markupHintNote;

  /// No description provided for @markupHintMove.
  ///
  /// In en, this message translates to:
  /// **'Tap a marking, then drag it or use the arrows.'**
  String get markupHintMove;

  /// No description provided for @markupHintRemove.
  ///
  /// In en, this message translates to:
  /// **'Tap a marking to remove it.'**
  String get markupHintRemove;

  /// No description provided for @markupHintHidden.
  ///
  /// In en, this message translates to:
  /// **'Markings are hidden. Turn them back on to edit.'**
  String get markupHintHidden;

  /// No description provided for @markupPenLabel.
  ///
  /// In en, this message translates to:
  /// **'{colour} pen stroke'**
  String markupPenLabel(String colour);

  /// No description provided for @markupHighlightLabel.
  ///
  /// In en, this message translates to:
  /// **'{colour} highlight'**
  String markupHighlightLabel(String colour);

  /// No description provided for @markupNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'{colour} note: {words}'**
  String markupNoteLabel(String colour, String words);

  /// No description provided for @markupNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get markupNoteTitle;

  /// No description provided for @markupNoteText.
  ///
  /// In en, this message translates to:
  /// **'Note text'**
  String get markupNoteText;

  /// No description provided for @markupNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Only you see this in the app. It is exported as a PDF note.'**
  String get markupNoteHint;

  /// No description provided for @markupNoteSave.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get markupNoteSave;

  /// No description provided for @markupNoteAtCentre.
  ///
  /// In en, this message translates to:
  /// **'Add a note at the centre of the page'**
  String get markupNoteAtCentre;

  /// No description provided for @markupListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is marked on this page yet.'**
  String get markupListEmpty;

  /// No description provided for @markupEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit the note'**
  String get markupEdit;

  /// No description provided for @markupDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this marking'**
  String get markupDelete;

  /// No description provided for @markupNudgeUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get markupNudgeUp;

  /// No description provided for @markupNudgeDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get markupNudgeDown;

  /// No description provided for @markupNudgeLeft.
  ///
  /// In en, this message translates to:
  /// **'Move left'**
  String get markupNudgeLeft;

  /// No description provided for @markupNudgeRight.
  ///
  /// In en, this message translates to:
  /// **'Move right'**
  String get markupNudgeRight;

  /// No description provided for @markupPageMissing.
  ///
  /// In en, this message translates to:
  /// **'This page no longer exists.'**
  String get markupPageMissing;

  /// No description provided for @markupPageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This page could not be opened.'**
  String get markupPageUnreadable;

  /// No description provided for @markupGone.
  ///
  /// In en, this message translates to:
  /// **'That marking was already removed.'**
  String get markupGone;

  /// No description provided for @markupTooMany.
  ///
  /// In en, this message translates to:
  /// **'A page holds at most {count} markings. Remove some to add more.'**
  String markupTooMany(int count);

  /// No description provided for @markupNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'A note holds at most {count} characters.'**
  String markupNoteTooLong(int count);

  /// No description provided for @markupNoteEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write something in the note first.'**
  String get markupNoteEmpty;

  /// No description provided for @markupInvalid.
  ///
  /// In en, this message translates to:
  /// **'That marking could not be saved.'**
  String get markupInvalid;

  /// No description provided for @markupUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Marking up failed ({code}).'**
  String markupUnexpected(String code);

  /// No description provided for @exportMarkings.
  ///
  /// In en, this message translates to:
  /// **'Include markings'**
  String get exportMarkings;

  /// No description provided for @exportMarkingsHint.
  ///
  /// In en, this message translates to:
  /// **'Pen and highlighter are drawn on the pages. Notes become PDF notes.'**
  String get exportMarkingsHint;

  /// No description provided for @exportImagesMarkingsNote.
  ///
  /// In en, this message translates to:
  /// **'Pen and highlighter are drawn on the images. Notes are left out.'**
  String get exportImagesMarkingsNote;

  /// No description provided for @exportCopyToPages.
  ///
  /// In en, this message translates to:
  /// **'Copy to other pages'**
  String get exportCopyToPages;

  /// No description provided for @exportFindWords.
  ///
  /// In en, this message translates to:
  /// **'Find words'**
  String get exportFindWords;

  /// No description provided for @exportFindLabel.
  ///
  /// In en, this message translates to:
  /// **'Words to black out'**
  String get exportFindLabel;

  /// No description provided for @exportFindAction.
  ///
  /// In en, this message translates to:
  /// **'Black out every match'**
  String get exportFindAction;

  /// No description provided for @exportFindNote.
  ///
  /// In en, this message translates to:
  /// **'Each line where the words appear gets a black box. Recognised text can miss words, so check every page.'**
  String get exportFindNote;

  /// No description provided for @exportFindNone.
  ///
  /// In en, this message translates to:
  /// **'No matches.'**
  String get exportFindNone;

  /// No description provided for @exportFindCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}} on {pages, plural, =1{1 page} other{{pages} pages}}. Check each page, because recognised text can miss words.'**
  String exportFindCount(int count, int pages);

  /// No description provided for @exportPrintSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to the printer.'**
  String get exportPrintSent;

  /// No description provided for @exportSaveAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF instead'**
  String get exportSaveAsPdf;

  /// No description provided for @exportCancelPrinting.
  ///
  /// In en, this message translates to:
  /// **'Cancel printing'**
  String get exportCancelPrinting;

  /// No description provided for @exportImportedHeader.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get exportImportedHeader;

  /// No description provided for @exportImportAdviceNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Only PDF files can be brought in here. Save the file as a PDF in the app that made it, then try again.'**
  String get exportImportAdviceNotSupported;

  /// No description provided for @exportImportAdviceDamaged.
  ///
  /// In en, this message translates to:
  /// **'Ask the sender for a new copy of the file.'**
  String get exportImportAdviceDamaged;

  /// No description provided for @exportImportAdviceProtected.
  ///
  /// In en, this message translates to:
  /// **'Open it in an app that knows the password, save a copy without a password, and bring that copy in.'**
  String get exportImportAdviceProtected;

  /// No description provided for @exportImportAdviceTooBig.
  ///
  /// In en, this message translates to:
  /// **'Split it into smaller files in another app first, then bring in each part.'**
  String get exportImportAdviceTooBig;

  /// No description provided for @exportImportAdviceFolder.
  ///
  /// In en, this message translates to:
  /// **'Go back to the library and import into a folder that still exists.'**
  String get exportImportAdviceFolder;

  /// No description provided for @exportImportAdviceUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Try again. If it keeps happening, the file may use a feature Brick Scan cannot read.'**
  String get exportImportAdviceUnexpected;

  /// No description provided for @exportTurnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left'**
  String get exportTurnLeft;

  /// No description provided for @exportTurnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right'**
  String get exportTurnRight;

  /// No description provided for @exportTurned.
  ///
  /// In en, this message translates to:
  /// **'Turned {degrees} degrees'**
  String exportTurned(int degrees);

  /// No description provided for @exportClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get exportClose;

  /// No description provided for @exportDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document} other{{count} documents}}'**
  String exportDocumentsTitle(int count);

  /// No description provided for @exportFormatImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get exportFormatImages;

  /// No description provided for @exportFormatWord.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get exportFormatWord;

  /// No description provided for @exportFileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get exportFileName;

  /// No description provided for @exportFileNameHint.
  ///
  /// In en, this message translates to:
  /// **'The file ends in .{extension}'**
  String exportFileNameHint(String extension);

  /// No description provided for @exportFileNameStemHint.
  ///
  /// In en, this message translates to:
  /// **'Page numbers are added after the name'**
  String get exportFileNameStemHint;

  /// No description provided for @exportFileNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'The document title will be used as the name.'**
  String get exportFileNameEmpty;

  /// No description provided for @exportPageSize.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get exportPageSize;

  /// No description provided for @exportFileSize.
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get exportFileSize;

  /// No description provided for @exportFullQuality.
  ///
  /// In en, this message translates to:
  /// **'Full quality'**
  String get exportFullQuality;

  /// No description provided for @exportUnderSize.
  ///
  /// In en, this message translates to:
  /// **'Under {size} MB'**
  String exportUnderSize(double size);

  /// No description provided for @exportFitUnder.
  ///
  /// In en, this message translates to:
  /// **'Fit under a size'**
  String get exportFitUnder;

  /// No description provided for @exportFitUnderLabel.
  ///
  /// In en, this message translates to:
  /// **'Largest file size in megabytes'**
  String get exportFitUnderLabel;

  /// No description provided for @exportReadySize.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String exportReadySize(int size);

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get exportDone;

  /// No description provided for @exportTextLayer.
  ///
  /// In en, this message translates to:
  /// **'Make text searchable in the PDF'**
  String get exportTextLayer;

  /// No description provided for @exportTextLayerReading.
  ///
  /// In en, this message translates to:
  /// **'Text is still being read, {done} of {total} pages'**
  String exportTextLayerReading(int done, int total);

  /// No description provided for @exportPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get exportPages;

  /// No description provided for @exportPagesAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String exportPagesAll(int count);

  /// No description provided for @exportPagesSome.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String exportPagesSome(int count, int total);

  /// No description provided for @exportPagesSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get exportPagesSelectAll;

  /// No description provided for @exportPagesSelectNone.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get exportPagesSelectNone;

  /// No description provided for @exportPageCheck.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String exportPageCheck(int page);

  /// No description provided for @exportImageType.
  ///
  /// In en, this message translates to:
  /// **'Image type'**
  String get exportImageType;

  /// No description provided for @exportJpegNote.
  ///
  /// In en, this message translates to:
  /// **'Smaller files, good for photos'**
  String get exportJpegNote;

  /// No description provided for @exportPngNote.
  ///
  /// In en, this message translates to:
  /// **'Exact pixels, larger files'**
  String get exportPngNote;

  /// No description provided for @exportPasswordRow.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get exportPasswordRow;

  /// No description provided for @exportPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'Password set'**
  String get exportPasswordSet;

  /// No description provided for @exportPasswordRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove password'**
  String get exportPasswordRemove;

  /// No description provided for @exportPasswordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get exportPasswordShow;

  /// No description provided for @exportPasswordUse.
  ///
  /// In en, this message translates to:
  /// **'Use this password'**
  String get exportPasswordUse;

  /// No description provided for @exportPasswordCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get exportPasswordCancel;

  /// No description provided for @exportWatermarkRow.
  ///
  /// In en, this message translates to:
  /// **'Watermark'**
  String get exportWatermarkRow;

  /// No description provided for @exportWatermarkNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get exportWatermarkNone;

  /// No description provided for @exportWatermarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove watermark'**
  String get exportWatermarkRemove;

  /// No description provided for @exportWatermarkLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 character left} other{{count} characters left}}'**
  String exportWatermarkLeft(int count);

  /// No description provided for @exportWatermarkPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview of page {page} with the watermark'**
  String exportWatermarkPreview(int page);

  /// No description provided for @exportTextNote.
  ///
  /// In en, this message translates to:
  /// **'The file holds the words, not the page layout.'**
  String get exportTextNote;

  /// No description provided for @exportNoText.
  ///
  /// In en, this message translates to:
  /// **'This document has no recognised text yet.'**
  String get exportNoText;

  /// No description provided for @exportFinishReading.
  ///
  /// In en, this message translates to:
  /// **'Finish reading first'**
  String get exportFinishReading;

  /// No description provided for @exportFinishReadingNote.
  ///
  /// In en, this message translates to:
  /// **'Unread pages are read before the file is made'**
  String get exportFinishReadingNote;

  /// No description provided for @exportWhatIsReady.
  ///
  /// In en, this message translates to:
  /// **'Export what is ready'**
  String get exportWhatIsReady;

  /// No description provided for @exportWhatIsReadyNote.
  ///
  /// In en, this message translates to:
  /// **'Unread pages are empty in the file'**
  String get exportWhatIsReadyNote;

  /// No description provided for @exportShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get exportShare;

  /// No description provided for @exportSave.
  ///
  /// In en, this message translates to:
  /// **'Save to files'**
  String get exportSave;

  /// No description provided for @exportPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get exportPrint;

  /// No description provided for @exportPrintNote.
  ///
  /// In en, this message translates to:
  /// **'Printing leaves out the password and the size limit.'**
  String get exportPrintNote;

  /// No description provided for @exportStepPages.
  ///
  /// In en, this message translates to:
  /// **'Preparing page {done} of {total}'**
  String exportStepPages(int done, int total);

  /// No description provided for @exportStepReading.
  ///
  /// In en, this message translates to:
  /// **'Reading text, page {done} of {total}'**
  String exportStepReading(int done, int total);

  /// No description provided for @exportStepDocument.
  ///
  /// In en, this message translates to:
  /// **'Document {number} of {count}'**
  String exportStepDocument(int number, int count);

  /// No description provided for @exportCancelExport.
  ///
  /// In en, this message translates to:
  /// **'Cancel export'**
  String get exportCancelExport;

  /// No description provided for @exportSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved, {size} MB.'**
  String exportSaved(double size);

  /// No description provided for @exportShared.
  ///
  /// In en, this message translates to:
  /// **'Shared.'**
  String get exportShared;

  /// No description provided for @exportNoPrinter.
  ///
  /// In en, this message translates to:
  /// **'Printing is not available on this device. Share the PDF or save it instead.'**
  String get exportNoPrinter;

  /// No description provided for @exportSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Split into documents'**
  String get exportSplitTitle;

  /// No description provided for @exportSplitClose.
  ///
  /// In en, this message translates to:
  /// **'Close split'**
  String get exportSplitClose;

  /// No description provided for @exportSplitWorking.
  ///
  /// In en, this message translates to:
  /// **'Making the new documents'**
  String get exportSplitWorking;

  /// No description provided for @exportSplitMissing.
  ///
  /// In en, this message translates to:
  /// **'This document no longer exists.'**
  String get exportSplitMissing;

  /// No description provided for @exportSplitDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this split?'**
  String get exportSplitDiscardTitle;

  /// No description provided for @exportSplitDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'The ranges and groups you made will be lost. Nothing has been changed.'**
  String get exportSplitDiscardMessage;

  /// No description provided for @exportSplitDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new document made.} other{{count} new documents made.}} The original is unchanged.'**
  String exportSplitDone(int count);

  /// No description provided for @exportSplitModeRanges.
  ///
  /// In en, this message translates to:
  /// **'Type ranges'**
  String get exportSplitModeRanges;

  /// No description provided for @exportSplitModePick.
  ///
  /// In en, this message translates to:
  /// **'Pick pages'**
  String get exportSplitModePick;

  /// No description provided for @exportSplitModeEach.
  ///
  /// In en, this message translates to:
  /// **'Every page'**
  String get exportSplitModeEach;

  /// No description provided for @exportSplitRangesLabel.
  ///
  /// In en, this message translates to:
  /// **'Page ranges, for example 1-2, 3-6'**
  String get exportSplitRangesLabel;

  /// No description provided for @exportSplitRangesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use page numbers from 1 to {count}, with commas between ranges such as 1-2, 3-6.'**
  String exportSplitRangesInvalid(int count);

  /// No description provided for @exportSplitEachNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page becomes its own document.} other{Each of the {count} pages becomes its own document.}}'**
  String exportSplitEachNote(int count);

  /// No description provided for @exportSplitPickHint.
  ///
  /// In en, this message translates to:
  /// **'Tap or drag over pages to put them in group {number}.'**
  String exportSplitPickHint(int number);

  /// No description provided for @exportSplitNewGroup.
  ///
  /// In en, this message translates to:
  /// **'Start group {number}'**
  String exportSplitNewGroup(int number);

  /// No description provided for @exportSplitPageInGroup.
  ///
  /// In en, this message translates to:
  /// **'Page {page}, in group {number}'**
  String exportSplitPageInGroup(int page, int number);

  /// No description provided for @exportSplitPageFree.
  ///
  /// In en, this message translates to:
  /// **'Page {page}, in no group'**
  String exportSplitPageFree(int page);

  /// No description provided for @exportSplitGroupBadge.
  ///
  /// In en, this message translates to:
  /// **'Group {number}'**
  String exportSplitGroupBadge(int number);

  /// No description provided for @exportSplitGroupGap.
  ///
  /// In en, this message translates to:
  /// **'Each group must be pages next to each other. Take out the gap or start a new group.'**
  String get exportSplitGroupGap;

  /// No description provided for @exportSplitEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type ranges or pick pages'**
  String get exportSplitEmpty;

  /// No description provided for @exportSplitResultHeader.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document} other{{count} documents}}'**
  String exportSplitResultHeader(int count);

  /// No description provided for @exportSplitResultRow.
  ///
  /// In en, this message translates to:
  /// **'Document {number}, {count, plural, =1{page {first}} other{pages {first} to {last}, {count} pages}}'**
  String exportSplitResultRow(int number, int count, int first, int last);

  /// No description provided for @exportSplitPreviewPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} in document {number}'**
  String exportSplitPreviewPage(int page, int number);

  /// No description provided for @exportSplitPartPage.
  ///
  /// In en, this message translates to:
  /// **'{title} (page {page})'**
  String exportSplitPartPage(String title, int page);

  /// No description provided for @exportSplitPartPages.
  ///
  /// In en, this message translates to:
  /// **'{title} (pages {first}-{last})'**
  String exportSplitPartPages(String title, int first, int last);

  /// No description provided for @exportSplitKeepNote.
  ///
  /// In en, this message translates to:
  /// **'The original stays as it is.'**
  String get exportSplitKeepNote;

  /// No description provided for @exportSplitTooMany.
  ///
  /// In en, this message translates to:
  /// **'A split cannot make more documents than the original has pages.'**
  String get exportSplitTooMany;

  /// No description provided for @exportSplitAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Split} =1{Make 1 document} other{Make {count} documents}}'**
  String exportSplitAction(int count);

  /// No description provided for @exportViewerClose.
  ///
  /// In en, this message translates to:
  /// **'Close preview'**
  String get exportViewerClose;

  /// No description provided for @exportViewerPosition.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String exportViewerPosition(int page, int total);

  /// No description provided for @exportPageOfDocument.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {title}, preview'**
  String exportPageOfDocument(int page, String title);

  /// No description provided for @exportMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get exportMoveUp;

  /// No description provided for @exportMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get exportMoveDown;

  /// No description provided for @exportUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get exportUndo;

  /// No description provided for @exportDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get exportDiscard;

  /// No description provided for @exportKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get exportKeepEditing;

  /// No description provided for @exportTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get exportTryAgain;

  /// No description provided for @exportToolBusy.
  ///
  /// In en, this message translates to:
  /// **'Another task is running on this document. Try again when it has finished.'**
  String get exportToolBusy;

  /// No description provided for @exportMergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge documents'**
  String get exportMergeTitle;

  /// No description provided for @exportMergeClose.
  ///
  /// In en, this message translates to:
  /// **'Close merge'**
  String get exportMergeClose;

  /// No description provided for @exportMergeStepChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get exportMergeStepChoose;

  /// No description provided for @exportMergeStepOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get exportMergeStepOrder;

  /// No description provided for @exportMergeSearch.
  ///
  /// In en, this message translates to:
  /// **'Find documents to merge'**
  String get exportMergeSearch;

  /// No description provided for @exportMergeSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get exportMergeSearchClear;

  /// No description provided for @exportMergeNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No documents match'**
  String get exportMergeNoMatch;

  /// No description provided for @exportMergeNoFolder.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get exportMergeNoFolder;

  /// No description provided for @exportMergeFolderLabel.
  ///
  /// In en, this message translates to:
  /// **'Folder {name}, {count, plural, =1{1 document} other{{count} documents}}'**
  String exportMergeFolderLabel(String name, int count);

  /// No description provided for @exportMergeFolderCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document} other{{count} documents}}'**
  String exportMergeFolderCount(int count);

  /// No description provided for @exportMergeFold.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get exportMergeFold;

  /// No description provided for @exportMergeUnfold.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get exportMergeUnfold;

  /// No description provided for @exportMergeRowLabel.
  ///
  /// In en, this message translates to:
  /// **'{title}, {count, plural, =1{1 page} other{{count} pages}}, in {folder}'**
  String exportMergeRowLabel(String title, int count, String folder);

  /// No description provided for @exportMergePosition.
  ///
  /// In en, this message translates to:
  /// **'{position, plural, other{No. {position}}}'**
  String exportMergePosition(int position);

  /// No description provided for @exportMergeChooseDocument.
  ///
  /// In en, this message translates to:
  /// **'Choose {title}'**
  String exportMergeChooseDocument(String title);

  /// No description provided for @exportMergeRemoved.
  ///
  /// In en, this message translates to:
  /// **'{title} was taken out of the merge.'**
  String exportMergeRemoved(String title);

  /// No description provided for @exportMergeAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add documents'**
  String get exportMergeAddMore;

  /// No description provided for @exportMergeTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title of the merged document'**
  String get exportMergeTitleLabel;

  /// No description provided for @exportMergeFolder.
  ///
  /// In en, this message translates to:
  /// **'Save in folder'**
  String get exportMergeFolder;

  /// No description provided for @exportMergeMoved.
  ///
  /// In en, this message translates to:
  /// **'Now {position} of {total}'**
  String exportMergeMoved(int position, int total);

  /// No description provided for @exportMergeRemove.
  ///
  /// In en, this message translates to:
  /// **'Take {title} out of the merge'**
  String exportMergeRemove(String title);

  /// No description provided for @exportMergeRowMenu.
  ///
  /// In en, this message translates to:
  /// **'More for {title}'**
  String exportMergeRowMenu(String title);

  /// No description provided for @exportMergeReorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder {title}'**
  String exportMergeReorder(String title);

  /// No description provided for @exportMergedPage.
  ///
  /// In en, this message translates to:
  /// **'Merged page {page} of {total}, preview'**
  String exportMergedPage(int page, int total);

  /// No description provided for @exportMergedPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page in total} other{{count} pages in total}}'**
  String exportMergedPages(int count);

  /// No description provided for @exportMergePreviewEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Merged order'**
  String get exportMergePreviewEyebrow;

  /// No description provided for @exportMergeDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this merge?'**
  String get exportMergeDiscardTitle;

  /// No description provided for @exportMergeDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your choices and order will be lost. Nothing has been changed.'**
  String get exportMergeDiscardMessage;

  /// No description provided for @exportMergeDone.
  ///
  /// In en, this message translates to:
  /// **'Merged document made. The originals are unchanged.'**
  String get exportMergeDone;

  /// No description provided for @exportMergeWorking.
  ///
  /// In en, this message translates to:
  /// **'Copying pages into the merged document'**
  String get exportMergeWorking;

  /// No description provided for @exportMergeChooseTwo.
  ///
  /// In en, this message translates to:
  /// **'Choose at least two documents'**
  String get exportMergeChooseTwo;

  /// No description provided for @exportMergeOverLimit.
  ///
  /// In en, this message translates to:
  /// **'A document can hold up to {limit} pages. Take a document out to merge.'**
  String exportMergeOverLimit(int limit);

  /// No description provided for @exportMergeChosen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing chosen yet} =1{1 document} other{{count} documents}}, {pages, plural, =1{1 page} other{{pages} pages}}'**
  String exportMergeChosen(int count, int pages);

  /// No description provided for @exportMergeAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Merge {count} documents}}'**
  String exportMergeAction(int count);

  /// No description provided for @exportMergeNext.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Next} =1{Next} other{Next, order {count} documents}}'**
  String exportMergeNext(int count);

  /// No description provided for @exportMergeNothingMessage.
  ///
  /// In en, this message translates to:
  /// **'Scan or import another document first, then merge.'**
  String get exportMergeNothingMessage;

  /// No description provided for @exportMergeListUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your documents could not be listed. Try again.'**
  String get exportMergeListUnavailable;

  /// No description provided for @eraseAction.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get eraseAction;

  /// No description provided for @eraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get eraseTitle;

  /// No description provided for @eraseLoading.
  ///
  /// In en, this message translates to:
  /// **'Opening the page'**
  String get eraseLoading;

  /// No description provided for @erasePageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page to erase on'**
  String get erasePageLabel;

  /// No description provided for @eraseHint.
  ///
  /// In en, this message translates to:
  /// **'Paint over what should go. The original photo keeps it, so use Redact to hide something for good.'**
  String get eraseHint;

  /// No description provided for @eraseAppliedHint.
  ///
  /// In en, this message translates to:
  /// **'This is the erased page. Keep it, or go back and change the painted area.'**
  String get eraseAppliedHint;

  /// No description provided for @erasePaint.
  ///
  /// In en, this message translates to:
  /// **'Paint'**
  String get erasePaint;

  /// No description provided for @eraseUnpaint.
  ///
  /// In en, this message translates to:
  /// **'Unpaint'**
  String get eraseUnpaint;

  /// No description provided for @eraseToolsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tool'**
  String get eraseToolsLabel;

  /// No description provided for @eraseBrushLabel.
  ///
  /// In en, this message translates to:
  /// **'Brush size'**
  String get eraseBrushLabel;

  /// No description provided for @eraseBrushSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get eraseBrushSmall;

  /// No description provided for @eraseBrushMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get eraseBrushMedium;

  /// No description provided for @eraseBrushLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get eraseBrushLarge;

  /// No description provided for @eraseUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get eraseUndo;

  /// No description provided for @eraseClear.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get eraseClear;

  /// No description provided for @eraseAddBox.
  ///
  /// In en, this message translates to:
  /// **'Add a box'**
  String get eraseAddBox;

  /// No description provided for @eraseBoxLabel.
  ///
  /// In en, this message translates to:
  /// **'Box to erase'**
  String get eraseBoxLabel;

  /// No description provided for @eraseBoxLeft.
  ///
  /// In en, this message translates to:
  /// **'Move the box left'**
  String get eraseBoxLeft;

  /// No description provided for @eraseBoxRight.
  ///
  /// In en, this message translates to:
  /// **'Move the box right'**
  String get eraseBoxRight;

  /// No description provided for @eraseBoxUp.
  ///
  /// In en, this message translates to:
  /// **'Move the box up'**
  String get eraseBoxUp;

  /// No description provided for @eraseBoxDown.
  ///
  /// In en, this message translates to:
  /// **'Move the box down'**
  String get eraseBoxDown;

  /// No description provided for @eraseBoxWider.
  ///
  /// In en, this message translates to:
  /// **'Make the box wider'**
  String get eraseBoxWider;

  /// No description provided for @eraseBoxNarrower.
  ///
  /// In en, this message translates to:
  /// **'Make the box narrower'**
  String get eraseBoxNarrower;

  /// No description provided for @eraseBoxTaller.
  ///
  /// In en, this message translates to:
  /// **'Make the box taller'**
  String get eraseBoxTaller;

  /// No description provided for @eraseBoxShorter.
  ///
  /// In en, this message translates to:
  /// **'Make the box shorter'**
  String get eraseBoxShorter;

  /// No description provided for @eraseApply.
  ///
  /// In en, this message translates to:
  /// **'Erase the painted area'**
  String get eraseApply;

  /// No description provided for @eraseWorking.
  ///
  /// In en, this message translates to:
  /// **'Filling from the paper around it'**
  String get eraseWorking;

  /// No description provided for @eraseKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get eraseKeep;

  /// No description provided for @eraseRepaint.
  ///
  /// In en, this message translates to:
  /// **'Change the painted area'**
  String get eraseRepaint;

  /// No description provided for @eraseShowBefore.
  ///
  /// In en, this message translates to:
  /// **'Show before'**
  String get eraseShowBefore;

  /// No description provided for @erasePaintedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing is painted} =1{1 painted stroke} other{{count} painted strokes}}'**
  String erasePaintedCount(int count);

  /// No description provided for @erasePageMissing.
  ///
  /// In en, this message translates to:
  /// **'This page no longer exists.'**
  String get erasePageMissing;

  /// No description provided for @erasePageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This page could not be opened.'**
  String get erasePageUnreadable;

  /// No description provided for @eraseNotScanned.
  ///
  /// In en, this message translates to:
  /// **'Only scanned pages can be erased.'**
  String get eraseNotScanned;

  /// No description provided for @eraseTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The painted area covers more than half of the page, so there is too little paper left to fill it from.'**
  String get eraseTooLarge;

  /// No description provided for @eraseInvalid.
  ///
  /// In en, this message translates to:
  /// **'That painted area could not be used.'**
  String get eraseInvalid;

  /// No description provided for @eraseUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Erasing failed ({code}).'**
  String eraseUnexpected(String code);

  /// No description provided for @cornersErasedNote.
  ///
  /// In en, this message translates to:
  /// **'This page has erased areas. After moving the corners, check them in Erase.'**
  String get cornersErasedNote;

  /// No description provided for @flattenAction.
  ///
  /// In en, this message translates to:
  /// **'Flatten curved page'**
  String get flattenAction;

  /// No description provided for @flattenStop.
  ///
  /// In en, this message translates to:
  /// **'Stop flattening'**
  String get flattenStop;

  /// No description provided for @flattenTitle.
  ///
  /// In en, this message translates to:
  /// **'Flatten'**
  String get flattenTitle;

  /// No description provided for @flattenLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking at the lines on the page'**
  String get flattenLooking;

  /// No description provided for @flattenHint.
  ///
  /// In en, this message translates to:
  /// **'This is the page with its lines made level. Keep it, or go back to leave the page as it was.'**
  String get flattenHint;

  /// No description provided for @flattenKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep flattened'**
  String get flattenKeep;

  /// No description provided for @flattenShowBefore.
  ///
  /// In en, this message translates to:
  /// **'Show before'**
  String get flattenShowBefore;

  /// No description provided for @flattenBeforeLabel.
  ///
  /// In en, this message translates to:
  /// **'The page as it is now'**
  String get flattenBeforeLabel;

  /// No description provided for @flattenAfterLabel.
  ///
  /// In en, this message translates to:
  /// **'The flattened page'**
  String get flattenAfterLabel;

  /// No description provided for @flattenUnchanged.
  ///
  /// In en, this message translates to:
  /// **'The page is unchanged.'**
  String get flattenUnchanged;

  /// No description provided for @flattenPageMissing.
  ///
  /// In en, this message translates to:
  /// **'This page no longer exists.'**
  String get flattenPageMissing;

  /// No description provided for @flattenDocumentMissing.
  ///
  /// In en, this message translates to:
  /// **'This document no longer exists.'**
  String get flattenDocumentMissing;

  /// No description provided for @flattenPageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This page could not be opened.'**
  String get flattenPageUnreadable;

  /// No description provided for @flattenNotScanned.
  ///
  /// In en, this message translates to:
  /// **'Only scanned pages can be flattened.'**
  String get flattenNotScanned;

  /// No description provided for @flattenNothingToGoBy.
  ///
  /// In en, this message translates to:
  /// **'This page cannot be flattened. It has too few lines of text to tell how it curves.'**
  String get flattenNothingToGoBy;

  /// No description provided for @flattenUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Flattening failed ({code}).'**
  String flattenUnexpected(String code);

  /// No description provided for @flattenAllMenu.
  ///
  /// In en, this message translates to:
  /// **'Flatten every page'**
  String get flattenAllMenu;

  /// No description provided for @flattenAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Flatten every page'**
  String get flattenAllTitle;

  /// No description provided for @flattenAllHint.
  ///
  /// In en, this message translates to:
  /// **'Each page is checked for curved lines and levelled. Pages that cannot be flattened are left as they are. The original photos are kept.'**
  String get flattenAllHint;

  /// No description provided for @flattenAllStart.
  ///
  /// In en, this message translates to:
  /// **'Start flattening'**
  String get flattenAllStart;

  /// No description provided for @flattenAllStop.
  ///
  /// In en, this message translates to:
  /// **'Stop flattening every page'**
  String get flattenAllStop;

  /// No description provided for @flattenAllCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get flattenAllCancel;

  /// No description provided for @flattenAllProgress.
  ///
  /// In en, this message translates to:
  /// **'Page {done} of {total}'**
  String flattenAllProgress(int done, int total);

  /// No description provided for @flattenAllDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No page was flattened} =1{1 page is flattened} other{{count} pages are flattened}}'**
  String flattenAllDone(int count);

  /// No description provided for @flattenAllStopped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page is back as it was} other{{count} pages are back as they were}}'**
  String flattenAllStopped(int count);

  /// No description provided for @flattenAllCancelled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Cancelled before any page was changed} =1{Cancelled after 1 page} other{Cancelled after {count} pages}}'**
  String flattenAllCancelled(int count);

  /// No description provided for @flattenAllRefused.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Page {pages} could not be flattened and was left as it is} other{Pages {pages} could not be flattened and were left as they are}}'**
  String flattenAllRefused(int count, String pages);

  /// No description provided for @flattenPageSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get flattenPageSeparator;

  /// No description provided for @finderMenu.
  ///
  /// In en, this message translates to:
  /// **'Find documents in photos'**
  String get finderMenu;

  /// No description provided for @finderTitle.
  ///
  /// In en, this message translates to:
  /// **'Find documents in photos'**
  String get finderTitle;

  /// No description provided for @finderIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Look through your photos for documents'**
  String get finderIntroTitle;

  /// No description provided for @finderIntroMessage.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan checks the photos on this device for papers, receipts, cards and whiteboards. The check happens on this device only, and nothing in your photo library is changed or deleted.'**
  String get finderIntroMessage;

  /// No description provided for @finderIntroContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get finderIntroContinue;

  /// No description provided for @finderIntroCancel.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get finderIntroCancel;

  /// No description provided for @finderDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'The photo library is off for Brick Scan'**
  String get finderDeniedTitle;

  /// No description provided for @finderDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'You can still pick the photos yourself, or turn on photo access in the system settings.'**
  String get finderDeniedMessage;

  /// No description provided for @finderPickPhotos.
  ///
  /// In en, this message translates to:
  /// **'Pick photos to import'**
  String get finderPickPhotos;

  /// No description provided for @finderOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get finderOpenSettings;

  /// No description provided for @finderLimitedNote.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan can see only the photos you shared with it.'**
  String get finderLimitedNote;

  /// No description provided for @finderChangeShared.
  ///
  /// In en, this message translates to:
  /// **'Change shared photos'**
  String get finderChangeShared;

  /// No description provided for @finderWindowLabel.
  ///
  /// In en, this message translates to:
  /// **'How far back to look'**
  String get finderWindowLabel;

  /// No description provided for @finderWindowThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get finderWindowThreeMonths;

  /// No description provided for @finderWindowYear.
  ///
  /// In en, this message translates to:
  /// **'12 months'**
  String get finderWindowYear;

  /// No description provided for @finderWindowEverything.
  ///
  /// In en, this message translates to:
  /// **'All photos'**
  String get finderWindowEverything;

  /// No description provided for @finderHint.
  ///
  /// In en, this message translates to:
  /// **'Choose how far back to look, then start. Results appear as they are found.'**
  String get finderHint;

  /// No description provided for @finderStart.
  ///
  /// In en, this message translates to:
  /// **'Find documents'**
  String get finderStart;

  /// No description provided for @finderResume.
  ///
  /// In en, this message translates to:
  /// **'Continue searching'**
  String get finderResume;

  /// No description provided for @finderAfresh.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get finderAfresh;

  /// No description provided for @finderStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get finderStop;

  /// No description provided for @finderProgress.
  ///
  /// In en, this message translates to:
  /// **'{checked} of {total} photos checked'**
  String finderProgress(int checked, int total);

  /// No description provided for @finderSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo could not be read and was skipped} other{{count} photos could not be read and were skipped}}'**
  String finderSkipped(int count);

  /// No description provided for @finderFinished.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Search finished. No document photos were found in this range.} =1{Search finished. 1 photo looks like a document.} other{Search finished. {count} photos look like documents.}}'**
  String finderFinished(int count);

  /// No description provided for @finderMonth.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String finderMonth(DateTime date);

  /// No description provided for @finderPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo from {date}'**
  String finderPhotoLabel(DateTime date);

  /// No description provided for @finderImport.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 photo} other{Import {count} photos}}'**
  String finderImport(int count);

  /// No description provided for @finderDismiss.
  ///
  /// In en, this message translates to:
  /// **'Do not suggest again'**
  String get finderDismiss;

  /// No description provided for @finderTogether.
  ///
  /// In en, this message translates to:
  /// **'Import as one document'**
  String get finderTogether;

  /// No description provided for @finderTogetherHint.
  ///
  /// In en, this message translates to:
  /// **'In date order. Otherwise each photo becomes its own document.'**
  String get finderTogetherHint;

  /// No description provided for @finderImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document made} other{{count} documents made}}'**
  String finderImported(int count);

  /// No description provided for @finderPhotoUnreadable.
  ///
  /// In en, this message translates to:
  /// **'A photo could not be read.'**
  String get finderPhotoUnreadable;

  /// No description provided for @finderUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Finding photos failed ({code}).'**
  String finderUnexpected(String code);

  /// No description provided for @finderForgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Forget reviewed photos'**
  String get finderForgetTitle;

  /// No description provided for @finderForgetHint.
  ///
  /// In en, this message translates to:
  /// **'Photos you imported or turned down can then be suggested again.'**
  String get finderForgetHint;

  /// No description provided for @finderForgetMessage.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan remembers which photos you imported or turned down so it does not suggest them twice. Your photos and documents are not touched.'**
  String get finderForgetMessage;

  /// No description provided for @finderForgetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get finderForgetConfirm;

  /// No description provided for @finderForgetCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get finderForgetCancel;

  /// No description provided for @finderForgotten.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing was remembered} =1{1 photo forgotten} other{{count} photos forgotten}}'**
  String finderForgotten(int count);

  /// No description provided for @vaultHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'BrickScan Vault'**
  String get vaultHomeTitle;

  /// No description provided for @vaultHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted · 100% on this phone'**
  String get vaultHomeSubtitle;

  /// No description provided for @vaultSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search names or text in your scans'**
  String get vaultSearchHint;

  /// No description provided for @vaultDocsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 doc} other{{count} docs}} · local'**
  String vaultDocsSummary(int count);

  /// No description provided for @vaultScanDocument.
  ///
  /// In en, this message translates to:
  /// **'Scan document'**
  String get vaultScanDocument;

  /// No description provided for @vaultImport.
  ///
  /// In en, this message translates to:
  /// **'Import into this folder'**
  String get vaultImport;

  /// No description provided for @docPagesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} pp'**
  String docPagesShort(int count);

  /// No description provided for @docKindPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get docKindPdf;

  /// No description provided for @docChanged.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String docChanged(DateTime date);

  /// No description provided for @captureClose.
  ///
  /// In en, this message translates to:
  /// **'Close the camera'**
  String get captureClose;

  /// No description provided for @reviewEditPage.
  ///
  /// In en, this message translates to:
  /// **'Edit page'**
  String get reviewEditPage;

  /// No description provided for @reviewPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {number} of {count}'**
  String reviewPageOf(int number, int count);

  /// No description provided for @reviewPixels.
  ///
  /// In en, this message translates to:
  /// **'{width} × {height} px'**
  String reviewPixels(int width, int height);

  /// No description provided for @reviewMeta.
  ///
  /// In en, this message translates to:
  /// **'{page} · {size} · {look}'**
  String reviewMeta(String page, String size, String look);

  /// No description provided for @editingUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get editingUndo;

  /// No description provided for @editingRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get editingRedo;

  /// No description provided for @editingUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone: {what}'**
  String editingUndone(String what);

  /// No description provided for @editingRedone.
  ///
  /// In en, this message translates to:
  /// **'Redone: {what}'**
  String editingRedone(String what);

  /// No description provided for @editingKindLook.
  ///
  /// In en, this message translates to:
  /// **'Look changed'**
  String get editingKindLook;

  /// No description provided for @editingKindSize.
  ///
  /// In en, this message translates to:
  /// **'Page size changed'**
  String get editingKindSize;

  /// No description provided for @editingKindRotate.
  ///
  /// In en, this message translates to:
  /// **'Page turned'**
  String get editingKindRotate;

  /// No description provided for @editingKindCorners.
  ///
  /// In en, this message translates to:
  /// **'Corners changed'**
  String get editingKindCorners;

  /// No description provided for @editingKindOrder.
  ///
  /// In en, this message translates to:
  /// **'Pages moved'**
  String get editingKindOrder;

  /// No description provided for @editingKindFlatten.
  ///
  /// In en, this message translates to:
  /// **'Flattening changed'**
  String get editingKindFlatten;

  /// No description provided for @editingKindAdjust.
  ///
  /// In en, this message translates to:
  /// **'Brightness and contrast changed'**
  String get editingKindAdjust;

  /// No description provided for @editingKindTrim.
  ///
  /// In en, this message translates to:
  /// **'Trim changed'**
  String get editingKindTrim;

  /// No description provided for @documentFailureTrimTooSmall.
  ///
  /// In en, this message translates to:
  /// **'That trim is too small to read. Make the frame larger.'**
  String get documentFailureTrimTooSmall;

  /// No description provided for @documentFailureInvalidTrim.
  ///
  /// In en, this message translates to:
  /// **'The trim has to stay inside the page.'**
  String get documentFailureInvalidTrim;

  /// No description provided for @adjustBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get adjustBrightness;

  /// No description provided for @adjustContrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get adjustContrast;

  /// No description provided for @adjustUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Unchanged'**
  String get adjustUnchanged;

  /// No description provided for @adjustLighter.
  ///
  /// In en, this message translates to:
  /// **'Lighter by {amount}'**
  String adjustLighter(int amount);

  /// No description provided for @adjustDarker.
  ///
  /// In en, this message translates to:
  /// **'Darker by {amount}'**
  String adjustDarker(int amount);

  /// No description provided for @adjustMoreContrast.
  ///
  /// In en, this message translates to:
  /// **'More contrast by {amount}'**
  String adjustMoreContrast(int amount);

  /// No description provided for @adjustLessContrast.
  ///
  /// In en, this message translates to:
  /// **'Less contrast by {amount}'**
  String adjustLessContrast(int amount);

  /// No description provided for @adjustResetBrightness.
  ///
  /// In en, this message translates to:
  /// **'Reset brightness'**
  String get adjustResetBrightness;

  /// No description provided for @adjustResetContrast.
  ///
  /// In en, this message translates to:
  /// **'Reset contrast'**
  String get adjustResetContrast;

  /// No description provided for @adjustLookEveryPage.
  ///
  /// In en, this message translates to:
  /// **'Use this look, brightness and contrast for every page'**
  String get adjustLookEveryPage;

  /// No description provided for @lookEditorPage.
  ///
  /// In en, this message translates to:
  /// **'Page {number}, look {look}, brightness {brightness}, contrast {contrast}'**
  String lookEditorPage(int number, String look, int brightness, int contrast);

  /// No description provided for @lookEditorLooks.
  ///
  /// In en, this message translates to:
  /// **'Looks'**
  String get lookEditorLooks;

  /// No description provided for @lookEditorRendering.
  ///
  /// In en, this message translates to:
  /// **'Making this look'**
  String get lookEditorRendering;

  /// No description provided for @trimApply.
  ///
  /// In en, this message translates to:
  /// **'Apply trim'**
  String get trimApply;

  /// No description provided for @trimWholePage.
  ///
  /// In en, this message translates to:
  /// **'Keep whole page'**
  String get trimWholePage;

  /// No description provided for @trimShape.
  ///
  /// In en, this message translates to:
  /// **'Trim shape'**
  String get trimShape;

  /// No description provided for @trimShapeFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get trimShapeFree;

  /// No description provided for @trimShapePreset.
  ///
  /// In en, this message translates to:
  /// **'Like {size}'**
  String trimShapePreset(String size);

  /// No description provided for @trimShapeSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get trimShapeSquare;

  /// No description provided for @trimHint.
  ///
  /// In en, this message translates to:
  /// **'Trim keeps the straightened page and cuts away its edges. Drag the frame, its corners or its edges.'**
  String get trimHint;

  /// No description provided for @trimTooSmall.
  ///
  /// In en, this message translates to:
  /// **'The frame is too small to read. Make it larger to apply the trim.'**
  String get trimTooSmall;

  /// No description provided for @trimFrame.
  ///
  /// In en, this message translates to:
  /// **'Trim frame'**
  String get trimFrame;

  /// No description provided for @trimFrameChosen.
  ///
  /// In en, this message translates to:
  /// **'Frame chosen'**
  String get trimFrameChosen;

  /// No description provided for @trimNudgePad.
  ///
  /// In en, this message translates to:
  /// **'Move the chosen part of the frame'**
  String get trimNudgePad;

  /// No description provided for @trimRemovedNotice.
  ///
  /// In en, this message translates to:
  /// **'The trim no longer fitted the new corners, so it was removed. Undo brings it back.'**
  String get trimRemovedNotice;

  /// No description provided for @cropChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropChoiceTitle;

  /// No description provided for @editingTurnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right'**
  String get editingTurnRight;

  /// No description provided for @editingTurnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left'**
  String get editingTurnLeft;

  /// No description provided for @editingTurnHalf.
  ///
  /// In en, this message translates to:
  /// **'Turn upside down'**
  String get editingTurnHalf;

  /// No description provided for @editingTrim.
  ///
  /// In en, this message translates to:
  /// **'Trim edges'**
  String get editingTrim;

  /// No description provided for @editingBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness and contrast'**
  String get editingBrightness;

  /// No description provided for @editingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{tool} (not available yet)'**
  String editingUnavailable(String tool);

  /// No description provided for @editingUnavailableReason.
  ///
  /// In en, this message translates to:
  /// **'This tool needs a storage update that is not in this version yet. Nothing was changed.'**
  String get editingUnavailableReason;

  /// No description provided for @editingNotForPdf.
  ///
  /// In en, this message translates to:
  /// **'{tool} (not for PDF pages)'**
  String editingNotForPdf(String tool);

  /// No description provided for @editingNotForPdfReason.
  ///
  /// In en, this message translates to:
  /// **'This page comes from a PDF. PDF pages can be turned, moved, marked up and deleted; the other tools need a scanned page.'**
  String get editingNotForPdfReason;

  /// No description provided for @editingNotForCard.
  ///
  /// In en, this message translates to:
  /// **'{tool} (not for ID card pages)'**
  String editingNotForCard(String tool);

  /// No description provided for @editingNotForCardReason.
  ///
  /// In en, this message translates to:
  /// **'This page holds both sides of a card, so it keeps the card’s size and is not split, erased or flattened.'**
  String get editingNotForCardReason;

  /// No description provided for @editingArrangePages.
  ///
  /// In en, this message translates to:
  /// **'Arrange pages'**
  String get editingArrangePages;

  /// No description provided for @editingLastPage.
  ///
  /// In en, this message translates to:
  /// **'A document needs at least one page. Delete the document instead.'**
  String get editingLastPage;

  /// No description provided for @editingSizeEveryPage.
  ///
  /// In en, this message translates to:
  /// **'Use this size for every page'**
  String get editingSizeEveryPage;

  /// No description provided for @editingEveryProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} pages'**
  String editingEveryProgress(int done, int total);

  /// No description provided for @editingStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get editingStop;

  /// No description provided for @editingSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get editingSizeTitle;

  /// No description provided for @editingSizeAutomaticDetail.
  ///
  /// In en, this message translates to:
  /// **'Follows the corners of the page'**
  String get editingSizeAutomaticDetail;

  /// No description provided for @editingSizeMillimetres.
  ///
  /// In en, this message translates to:
  /// **'{width} × {height} mm'**
  String editingSizeMillimetres(String width, String height);

  /// No description provided for @editingSizeInches.
  ///
  /// In en, this message translates to:
  /// **'{width} × {height} in'**
  String editingSizeInches(String width, String height);

  /// No description provided for @editingDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get editingDiscardTitle;

  /// No description provided for @editingDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'The changes you made here have not been applied to the page yet.'**
  String get editingDiscardMessage;

  /// No description provided for @editingKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get editingKeepEditing;

  /// No description provided for @editingDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get editingDiscard;

  /// No description provided for @editingApplyChanges.
  ///
  /// In en, this message translates to:
  /// **'Apply changes'**
  String get editingApplyChanges;

  /// No description provided for @editingSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the pages you just scanned?'**
  String get editingSessionTitle;

  /// No description provided for @editingSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Discarding removes the page you just scanned from this device. This can’t be undone.} other{Discarding removes the {count} pages you just scanned from this device. This can’t be undone.}}'**
  String editingSessionMessage(int count);

  /// No description provided for @editingSaveAsDocument.
  ///
  /// In en, this message translates to:
  /// **'Save as document'**
  String get editingSaveAsDocument;

  /// No description provided for @editingDiscardPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Discard 1 page} other{Discard {count} pages}}'**
  String editingDiscardPages(int count);

  /// No description provided for @editingCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get editingCancel;

  /// No description provided for @editingClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get editingClose;

  /// No description provided for @editingNoEdges.
  ///
  /// In en, this message translates to:
  /// **'No edges were found in this picture, so there is nothing to reset to.'**
  String get editingNoEdges;

  /// No description provided for @editingCornersHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a corner or an edge. Tap a corner to move it with the arrow buttons.'**
  String get editingCornersHint;

  /// No description provided for @editingCornerChosen.
  ///
  /// In en, this message translates to:
  /// **'{corner} chosen'**
  String editingCornerChosen(String corner);

  /// No description provided for @editingNudgePad.
  ///
  /// In en, this message translates to:
  /// **'Move the chosen corner'**
  String get editingNudgePad;

  /// No description provided for @editingSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get editingSave;

  /// No description provided for @editingDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get editingDone;

  /// No description provided for @editingCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get editingCrop;

  /// No description provided for @editingLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get editingLook;

  /// No description provided for @editingTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn'**
  String get editingTurn;

  /// No description provided for @editingDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get editingDelete;

  /// No description provided for @editingMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get editingMore;

  /// No description provided for @editingPageAnnounce.
  ///
  /// In en, this message translates to:
  /// **'Page {number} of {count}, {look}'**
  String editingPageAnnounce(int number, int count, String look);

  /// No description provided for @editingPdfNote.
  ///
  /// In en, this message translates to:
  /// **'This page comes from a PDF, so fewer tools are offered.'**
  String get editingPdfNote;

  /// No description provided for @editingPreviousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get editingPreviousPage;

  /// No description provided for @editingNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get editingNextPage;

  /// No description provided for @editingGridTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String editingGridTitle(int count);

  /// No description provided for @editingSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get editingSelect;

  /// No description provided for @editingSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get editingSelectAll;

  /// No description provided for @editingClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get editingClearSelection;

  /// No description provided for @editingSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String editingSelectedCount(int count);

  /// No description provided for @editingMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get editingMoveTo;

  /// No description provided for @editingMoveToTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to position'**
  String get editingMoveToTitle;

  /// No description provided for @editingMoveToLabel.
  ///
  /// In en, this message translates to:
  /// **'New position, 1 to {count}'**
  String editingMoveToLabel(int count);

  /// No description provided for @editingMoveToInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to {count}.'**
  String editingMoveToInvalid(int count);

  /// No description provided for @editingMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get editingMove;

  /// No description provided for @editingDeletePages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 page} other{Delete {count} pages}}'**
  String editingDeletePages(int count);

  /// No description provided for @editingDeletePagesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 page?} other{Delete {count} pages?}}'**
  String editingDeletePagesTitle(int count);

  /// No description provided for @editingDeletePagesMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The page will be removed from this device. This can’t be undone.} other{{count} pages will be removed from this device. This can’t be undone.}}'**
  String editingDeletePagesMessage(int count);

  /// No description provided for @editingDeleteAllRefused.
  ///
  /// In en, this message translates to:
  /// **'Every page is chosen. A document needs at least one page, so delete the document instead.'**
  String get editingDeleteAllRefused;

  /// No description provided for @editingPageTile.
  ///
  /// In en, this message translates to:
  /// **'Page {number}, {look}'**
  String editingPageTile(int number, String look);

  /// No description provided for @editingKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get editingKeep;

  /// No description provided for @documentBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get documentBack;

  /// No description provided for @documentMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get documentMore;

  /// No description provided for @documentFind.
  ///
  /// In en, this message translates to:
  /// **'Find in scan'**
  String get documentFind;

  /// No description provided for @documentShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get documentShare;

  /// No description provided for @documentUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get documentUndo;

  /// No description provided for @documentToolsLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan tools'**
  String get documentToolsLabel;

  /// No description provided for @documentPagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get documentPagesLabel;

  /// No description provided for @documentTitleRename.
  ///
  /// In en, this message translates to:
  /// **'{title}. Rename'**
  String documentTitleRename(String title);

  /// No description provided for @documentToolBlocked.
  ///
  /// In en, this message translates to:
  /// **'{tool}, unavailable: {reason}'**
  String documentToolBlocked(String tool, String reason);

  /// No description provided for @documentToolShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get documentToolShare;

  /// No description provided for @documentToolSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get documentToolSign;

  /// No description provided for @documentToolAddPages.
  ///
  /// In en, this message translates to:
  /// **'Add pages'**
  String get documentToolAddPages;

  /// No description provided for @documentToolText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get documentToolText;

  /// No description provided for @documentToolEditPages.
  ///
  /// In en, this message translates to:
  /// **'Edit pages'**
  String get documentToolEditPages;

  /// No description provided for @documentToolCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get documentToolCopyText;

  /// No description provided for @documentToolFind.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get documentToolFind;

  /// No description provided for @documentToolMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get documentToolMerge;

  /// No description provided for @documentToolSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get documentToolSplit;

  /// No description provided for @documentToolRedact.
  ///
  /// In en, this message translates to:
  /// **'Black out'**
  String get documentToolRedact;

  /// No description provided for @documentToolStamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get documentToolStamps;

  /// No description provided for @documentToolWatermark.
  ///
  /// In en, this message translates to:
  /// **'Watermark'**
  String get documentToolWatermark;

  /// No description provided for @documentToolPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get documentToolPrint;

  /// No description provided for @documentToolRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get documentToolRename;

  /// No description provided for @documentToolMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get documentToolMove;

  /// No description provided for @documentToolDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get documentToolDelete;

  /// No description provided for @documentToolInfo.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get documentToolInfo;

  /// No description provided for @documentToolRecognition.
  ///
  /// In en, this message translates to:
  /// **'Text reading'**
  String get documentToolRecognition;

  /// No description provided for @documentToolContact.
  ///
  /// In en, this message translates to:
  /// **'Make a contact'**
  String get documentToolContact;

  /// No description provided for @documentToolPageGrid.
  ///
  /// In en, this message translates to:
  /// **'Arrange pages'**
  String get documentToolPageGrid;

  /// No description provided for @documentToolLargerPages.
  ///
  /// In en, this message translates to:
  /// **'Larger pages'**
  String get documentToolLargerPages;

  /// No description provided for @documentToolSmallerPages.
  ///
  /// In en, this message translates to:
  /// **'Smaller pages'**
  String get documentToolSmallerPages;

  /// No description provided for @documentBlockOnePage.
  ///
  /// In en, this message translates to:
  /// **'This scan has only one page'**
  String get documentBlockOnePage;

  /// No description provided for @documentBlockPageLimit.
  ///
  /// In en, this message translates to:
  /// **'This scan has reached 200 pages'**
  String get documentBlockPageLimit;

  /// No description provided for @documentBlockNotOnePage.
  ///
  /// In en, this message translates to:
  /// **'Works on one-page scans only'**
  String get documentBlockNotOnePage;

  /// No description provided for @documentBlockNoText.
  ///
  /// In en, this message translates to:
  /// **'No text has been read yet'**
  String get documentBlockNoText;

  /// No description provided for @documentBlockLargest.
  ///
  /// In en, this message translates to:
  /// **'Pages are already at their largest'**
  String get documentBlockLargest;

  /// No description provided for @documentBlockSmallest.
  ///
  /// In en, this message translates to:
  /// **'Pages are already at their smallest'**
  String get documentBlockSmallest;

  /// No description provided for @documentBlockNotBuilt.
  ///
  /// In en, this message translates to:
  /// **'Not available in this build yet'**
  String get documentBlockNotBuilt;

  /// No description provided for @documentBlockNotInVersion.
  ///
  /// In en, this message translates to:
  /// **'Not available in this version yet'**
  String get documentBlockNotInVersion;

  /// No description provided for @documentBlockNoImageClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copying images is not supported on this device'**
  String get documentBlockNoImageClipboard;

  /// No description provided for @documentGroupDocument.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get documentGroupDocument;

  /// No description provided for @documentGroupText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get documentGroupText;

  /// No description provided for @documentGroupPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get documentGroupPages;

  /// No description provided for @documentGroupTools.
  ///
  /// In en, this message translates to:
  /// **'PDF tools'**
  String get documentGroupTools;

  /// No description provided for @documentGroupRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get documentGroupRemove;

  /// No description provided for @documentGroupPage.
  ///
  /// In en, this message translates to:
  /// **'This page'**
  String get documentGroupPage;

  /// No description provided for @documentPageMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Page options'**
  String get documentPageMenuTitle;

  /// No description provided for @documentCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied.'**
  String get documentCopied;

  /// No description provided for @documentCopiedLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unsure line left out.} other{{count} unsure lines left out.}}'**
  String documentCopiedLeftOut(int count);

  /// No description provided for @documentCopiedUnfinished.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page is not read yet.} other{{count} pages are not read yet.}}'**
  String documentCopiedUnfinished(int count);

  /// No description provided for @documentTextReading.
  ///
  /// In en, this message translates to:
  /// **'Reading text {done} of {total}'**
  String documentTextReading(int done, int total);

  /// No description provided for @documentTextWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to read text'**
  String get documentTextWaiting;

  /// No description provided for @documentTextStopped.
  ///
  /// In en, this message translates to:
  /// **'Text reading paused'**
  String get documentTextStopped;

  /// No description provided for @documentTextFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page could not be read} other{{count} pages could not be read}}'**
  String documentTextFailed(int count);

  /// No description provided for @documentTextDone.
  ///
  /// In en, this message translates to:
  /// **'Text ready'**
  String get documentTextDone;

  /// No description provided for @documentTextNone.
  ///
  /// In en, this message translates to:
  /// **'No text read'**
  String get documentTextNone;

  /// No description provided for @documentSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Title ideas from the text'**
  String get documentSuggestionsTitle;

  /// No description provided for @documentSuggestionsHide.
  ///
  /// In en, this message translates to:
  /// **'Hide title ideas'**
  String get documentSuggestionsHide;

  /// No description provided for @documentPageTile.
  ///
  /// In en, this message translates to:
  /// **'Page {number} of {count}, {state}. Hold for page tools'**
  String documentPageTile(int number, int count, String state);

  /// No description provided for @documentPageTextReady.
  ///
  /// In en, this message translates to:
  /// **'text ready'**
  String get documentPageTextReady;

  /// No description provided for @documentPageTextWaiting.
  ///
  /// In en, this message translates to:
  /// **'text not read yet'**
  String get documentPageTextWaiting;

  /// No description provided for @documentPageTextFailed.
  ///
  /// In en, this message translates to:
  /// **'text could not be read'**
  String get documentPageTextFailed;

  /// No description provided for @documentPageNoText.
  ///
  /// In en, this message translates to:
  /// **'No text on this page'**
  String get documentPageNoText;

  /// No description provided for @documentRenamed.
  ///
  /// In en, this message translates to:
  /// **'Scan renamed'**
  String get documentRenamed;

  /// No description provided for @documentRenameSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get documentRenameSave;

  /// No description provided for @documentRenameCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get documentRenameCancel;

  /// No description provided for @documentTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Name this scan'**
  String get documentTitleHint;

  /// No description provided for @documentTitleClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get documentTitleClear;

  /// No description provided for @documentTitleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get documentTitleEmpty;

  /// No description provided for @documentTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use 80 characters or fewer'**
  String get documentTitleTooLong;

  /// No description provided for @documentMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get documentMoveTitle;

  /// No description provided for @documentNoFolder.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get documentNoFolder;

  /// No description provided for @documentMoved.
  ///
  /// In en, this message translates to:
  /// **'Scan moved'**
  String get documentMoved;

  /// No description provided for @documentInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get documentInfoTitle;

  /// No description provided for @documentInfoClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get documentInfoClose;

  /// No description provided for @documentInfoPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get documentInfoPages;

  /// No description provided for @documentInfoSize.
  ///
  /// In en, this message translates to:
  /// **'Stored size'**
  String get documentInfoSize;

  /// No description provided for @documentInfoSizeNote.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get documentInfoSizeNote;

  /// No description provided for @documentInfoTitleRow.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get documentInfoTitleRow;

  /// No description provided for @documentInfoFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get documentInfoFolder;

  /// No description provided for @documentInfoKind.
  ///
  /// In en, this message translates to:
  /// **'Made from'**
  String get documentInfoKind;

  /// No description provided for @documentInfoImported.
  ///
  /// In en, this message translates to:
  /// **'Imported PDF'**
  String get documentInfoImported;

  /// No description provided for @documentInfoScanned.
  ///
  /// In en, this message translates to:
  /// **'Camera or photos'**
  String get documentInfoScanned;

  /// No description provided for @documentInfoCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get documentInfoCreated;

  /// No description provided for @documentInfoChanged.
  ///
  /// In en, this message translates to:
  /// **'Last changed'**
  String get documentInfoChanged;

  /// No description provided for @documentInfoPageSizes.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get documentInfoPageSizes;

  /// No description provided for @documentInfoMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed sizes'**
  String get documentInfoMixed;

  /// No description provided for @documentInfoLooks.
  ///
  /// In en, this message translates to:
  /// **'Looks'**
  String get documentInfoLooks;

  /// No description provided for @documentInfoText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get documentInfoText;

  /// No description provided for @documentInfoLanguages.
  ///
  /// In en, this message translates to:
  /// **'Text languages'**
  String get documentInfoLanguages;

  /// No description provided for @documentInfoRecogniser.
  ///
  /// In en, this message translates to:
  /// **'Reader version'**
  String get documentInfoRecogniser;

  /// No description provided for @documentInfoMarkings.
  ///
  /// In en, this message translates to:
  /// **'Signatures and marks'**
  String get documentInfoMarkings;

  /// No description provided for @documentInfoNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get documentInfoNone;

  /// No description provided for @documentSizeKb.
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String documentSizeKb(String size);

  /// No description provided for @documentSizeMb.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String documentSizeMb(String size);

  /// No description provided for @documentRecognitionTitle.
  ///
  /// In en, this message translates to:
  /// **'Text reading'**
  String get documentRecognitionTitle;

  /// No description provided for @documentRecognitionReading.
  ///
  /// In en, this message translates to:
  /// **'Reading text'**
  String get documentRecognitionReading;

  /// No description provided for @documentRecognitionIdle.
  ///
  /// In en, this message translates to:
  /// **'Text reading'**
  String get documentRecognitionIdle;

  /// No description provided for @documentRecognitionStop.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get documentRecognitionStop;

  /// No description provided for @documentRecognitionResume.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get documentRecognitionResume;

  /// No description provided for @documentRecognitionRetry.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Try the failed page again} other{Try {count} failed pages again}}'**
  String documentRecognitionRetry(int count);

  /// No description provided for @documentRecognitionAgain.
  ///
  /// In en, this message translates to:
  /// **'Read text again'**
  String get documentRecognitionAgain;

  /// No description provided for @documentRecognitionAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'Read all pages again?'**
  String get documentRecognitionAgainTitle;

  /// No description provided for @documentRecognitionAgainMessage.
  ///
  /// In en, this message translates to:
  /// **'The current text stays until the new reading of each page is ready.'**
  String get documentRecognitionAgainMessage;

  /// No description provided for @documentRecognitionPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get documentRecognitionPages;

  /// No description provided for @documentReadReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get documentReadReady;

  /// No description provided for @documentReadRunning.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get documentReadRunning;

  /// No description provided for @documentReadWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get documentReadWaiting;

  /// No description provided for @documentReadStopped.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get documentReadStopped;

  /// No description provided for @documentReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get documentReadFailed;

  /// No description provided for @documentLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Text languages'**
  String get documentLanguagesTitle;

  /// No description provided for @documentLanguagesNote.
  ///
  /// In en, this message translates to:
  /// **'Choose none to let the reader try every language.'**
  String get documentLanguagesNote;

  /// No description provided for @documentLanguagesUse.
  ///
  /// In en, this message translates to:
  /// **'Use these languages'**
  String get documentLanguagesUse;

  /// No description provided for @documentLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get documentLanguageEn;

  /// No description provided for @documentLanguageFr.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get documentLanguageFr;

  /// No description provided for @documentLanguageDe.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get documentLanguageDe;

  /// No description provided for @documentLanguageEs.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get documentLanguageEs;

  /// No description provided for @documentLanguageIt.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get documentLanguageIt;

  /// No description provided for @documentLanguagePt.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get documentLanguagePt;

  /// No description provided for @documentLanguageNl.
  ///
  /// In en, this message translates to:
  /// **'Dutch'**
  String get documentLanguageNl;

  /// No description provided for @documentLanguageSv.
  ///
  /// In en, this message translates to:
  /// **'Swedish'**
  String get documentLanguageSv;

  /// No description provided for @documentLanguageDa.
  ///
  /// In en, this message translates to:
  /// **'Danish'**
  String get documentLanguageDa;

  /// No description provided for @documentLanguageNb.
  ///
  /// In en, this message translates to:
  /// **'Norwegian'**
  String get documentLanguageNb;

  /// No description provided for @documentLanguageFi.
  ///
  /// In en, this message translates to:
  /// **'Finnish'**
  String get documentLanguageFi;

  /// No description provided for @documentLanguagePl.
  ///
  /// In en, this message translates to:
  /// **'Polish'**
  String get documentLanguagePl;

  /// No description provided for @documentLanguageTr.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get documentLanguageTr;

  /// No description provided for @documentLanguageRo.
  ///
  /// In en, this message translates to:
  /// **'Romanian'**
  String get documentLanguageRo;

  /// No description provided for @documentLanguageHu.
  ///
  /// In en, this message translates to:
  /// **'Hungarian'**
  String get documentLanguageHu;

  /// No description provided for @documentTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get documentTextTitle;

  /// No description provided for @documentTextShare.
  ///
  /// In en, this message translates to:
  /// **'Share text'**
  String get documentTextShare;

  /// No description provided for @documentTextEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No text yet'**
  String get documentTextEmptyTitle;

  /// No description provided for @documentTextEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Text appears here once the pages have been read.'**
  String get documentTextEmptyMessage;

  /// No description provided for @documentOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open page'**
  String get documentOpenPage;

  /// No description provided for @documentPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {number} of {count}'**
  String documentPageOf(int number, int count);

  /// No description provided for @documentUnsureLine.
  ///
  /// In en, this message translates to:
  /// **'Unsure: {text}'**
  String documentUnsureLine(String text);

  /// No description provided for @documentFindLabel.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get documentFindLabel;

  /// No description provided for @documentFindHint.
  ///
  /// In en, this message translates to:
  /// **'Word or phrase'**
  String get documentFindHint;

  /// No description provided for @documentFindNone.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get documentFindNone;

  /// No description provided for @documentFindCount.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String documentFindCount(int current, int total);

  /// No description provided for @documentFindPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get documentFindPrevious;

  /// No description provided for @documentFindNext.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get documentFindNext;

  /// No description provided for @documentFindClose.
  ///
  /// In en, this message translates to:
  /// **'Close find'**
  String get documentFindClose;

  /// No description provided for @documentGoToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get documentGoToPage;

  /// No description provided for @documentPreviousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get documentPreviousPage;

  /// No description provided for @documentNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get documentNextPage;

  /// No description provided for @documentPageEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get documentPageEdit;

  /// No description provided for @documentPageLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get documentPageLook;

  /// No description provided for @documentPageCorners.
  ///
  /// In en, this message translates to:
  /// **'Corners'**
  String get documentPageCorners;

  /// No description provided for @documentPageRotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate left'**
  String get documentPageRotateLeft;

  /// No description provided for @documentPageRotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get documentPageRotateRight;

  /// No description provided for @documentPageAllTools.
  ///
  /// In en, this message translates to:
  /// **'Page tools'**
  String get documentPageAllTools;

  /// No description provided for @documentPageShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get documentPageShare;

  /// No description provided for @documentPageText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get documentPageText;

  /// No description provided for @documentPageSign.
  ///
  /// In en, this message translates to:
  /// **'Sign this page'**
  String get documentPageSign;

  /// No description provided for @documentPageCodes.
  ///
  /// In en, this message translates to:
  /// **'Codes on page'**
  String get documentPageCodes;

  /// No description provided for @documentPageBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get documentPageBrightness;

  /// No description provided for @documentPageTrim.
  ///
  /// In en, this message translates to:
  /// **'Trim edges'**
  String get documentPageTrim;

  /// No description provided for @documentPageCopyImage.
  ///
  /// In en, this message translates to:
  /// **'Copy image'**
  String get documentPageCopyImage;

  /// No description provided for @documentLookChanged.
  ///
  /// In en, this message translates to:
  /// **'Look changed'**
  String get documentLookChanged;

  /// No description provided for @documentPageRotated.
  ///
  /// In en, this message translates to:
  /// **'Page rotated'**
  String get documentPageRotated;

  /// No description provided for @captureAutoShort.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get captureAutoShort;

  /// No description provided for @captureAutoSwitch.
  ///
  /// In en, this message translates to:
  /// **'Take pictures automatically'**
  String get captureAutoSwitch;

  /// No description provided for @captureAutoSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'A picture is taken when the page is held steady'**
  String get captureAutoSwitchHint;

  /// No description provided for @captureSessionHeader.
  ///
  /// In en, this message translates to:
  /// **'Start each scan as'**
  String get captureSessionHeader;

  /// No description provided for @captureSessionOne.
  ///
  /// In en, this message translates to:
  /// **'All pages in one document'**
  String get captureSessionOne;

  /// No description provided for @captureSessionEach.
  ///
  /// In en, this message translates to:
  /// **'Each picture its own document'**
  String get captureSessionEach;

  /// No description provided for @captureGridSwitch.
  ///
  /// In en, this message translates to:
  /// **'Framing grid'**
  String get captureGridSwitch;

  /// No description provided for @captureImportEdgesSwitch.
  ///
  /// In en, this message translates to:
  /// **'Find edges of imported pictures'**
  String get captureImportEdgesSwitch;

  /// No description provided for @captureImportEdgesHint.
  ///
  /// In en, this message translates to:
  /// **'Off keeps the whole picture'**
  String get captureImportEdgesHint;

  /// No description provided for @captureLookHeader.
  ///
  /// In en, this message translates to:
  /// **'Look for new pages'**
  String get captureLookHeader;

  /// No description provided for @captureSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan settings'**
  String get captureSettingsTitle;

  /// No description provided for @captureSettingsOpen.
  ///
  /// In en, this message translates to:
  /// **'Scan settings'**
  String get captureSettingsOpen;

  /// No description provided for @captureLightLabel.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get captureLightLabel;

  /// No description provided for @captureLightAuto.
  ///
  /// In en, this message translates to:
  /// **'Light: automatic'**
  String get captureLightAuto;

  /// No description provided for @captureLightOn.
  ///
  /// In en, this message translates to:
  /// **'Light: on'**
  String get captureLightOn;

  /// No description provided for @captureLightOff.
  ///
  /// In en, this message translates to:
  /// **'Light: off'**
  String get captureLightOff;

  /// No description provided for @captureLightRefused.
  ///
  /// In en, this message translates to:
  /// **'The light is in use by another app'**
  String get captureLightRefused;

  /// No description provided for @captureGuideLabel.
  ///
  /// In en, this message translates to:
  /// **'What you are scanning'**
  String get captureGuideLabel;

  /// No description provided for @captureGuideDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get captureGuideDocument;

  /// No description provided for @captureGuideIdCard.
  ///
  /// In en, this message translates to:
  /// **'ID card'**
  String get captureGuideIdCard;

  /// No description provided for @captureGuideBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get captureGuideBook;

  /// No description provided for @captureGuideBusinessCard.
  ///
  /// In en, this message translates to:
  /// **'Business card'**
  String get captureGuideBusinessCard;

  /// No description provided for @captureHintPointAtPage.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a page'**
  String get captureHintPointAtPage;

  /// No description provided for @captureHintMoveCloser.
  ///
  /// In en, this message translates to:
  /// **'Move closer to the page'**
  String get captureHintMoveCloser;

  /// No description provided for @captureHintDark.
  ///
  /// In en, this message translates to:
  /// **'Too dark. Turn on the light or find more light'**
  String get captureHintDark;

  /// No description provided for @captureHintGlare.
  ///
  /// In en, this message translates to:
  /// **'Glare on the page. Tilt the phone a little'**
  String get captureHintGlare;

  /// No description provided for @captureHintTakeByHand.
  ///
  /// In en, this message translates to:
  /// **'No page edges found. Take the picture yourself'**
  String get captureHintTakeByHand;

  /// No description provided for @captureHoldStill.
  ///
  /// In en, this message translates to:
  /// **'Hold still'**
  String get captureHoldStill;

  /// No description provided for @captureNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get captureNextPage;

  /// No description provided for @captureStillLooking.
  ///
  /// In en, this message translates to:
  /// **'Still looking'**
  String get captureStillLooking;

  /// No description provided for @captureAutoPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused after {count} pictures in a row'**
  String captureAutoPaused(int count);

  /// No description provided for @captureKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get captureKeepGoing;

  /// No description provided for @captureDiscardScan.
  ///
  /// In en, this message translates to:
  /// **'Discard this scan'**
  String get captureDiscardScan;

  /// No description provided for @captureDiscardScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this scan?'**
  String get captureDiscardScanTitle;

  /// No description provided for @captureDiscardScanMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This removes the 1 page you took.} other{This removes the {count} pages you took.}} It cannot be undone.'**
  String captureDiscardScanMessage(int count);

  /// No description provided for @captureDiscardScanConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Discard 1 page} other{Discard {count} pages}}'**
  String captureDiscardScanConfirm(int count);

  /// No description provided for @captureCardTurnOver.
  ///
  /// In en, this message translates to:
  /// **'Turn the card over'**
  String get captureCardTurnOver;

  /// No description provided for @captureNoteIntro.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone over a page. Brick takes the picture when it is steady'**
  String get captureNoteIntro;

  /// No description provided for @captureNoteGuideOn.
  ///
  /// In en, this message translates to:
  /// **'Scanning: {guide}'**
  String captureNoteGuideOn(String guide);

  /// No description provided for @captureNoteSessionLater.
  ///
  /// In en, this message translates to:
  /// **'This applies from the next picture'**
  String get captureNoteSessionLater;

  /// No description provided for @captureNoteAutoLight.
  ///
  /// In en, this message translates to:
  /// **'The light turned on because it is dark'**
  String get captureNoteAutoLight;

  /// No description provided for @captureRetakeBanner.
  ///
  /// In en, this message translates to:
  /// **'Retaking page {number}'**
  String captureRetakeBanner(int number);

  /// No description provided for @captureCancelRetake.
  ///
  /// In en, this message translates to:
  /// **'Cancel retake'**
  String get captureCancelRetake;

  /// No description provided for @captureCameraView.
  ///
  /// In en, this message translates to:
  /// **'Camera view'**
  String get captureCameraView;

  /// No description provided for @captureFocusOnPage.
  ///
  /// In en, this message translates to:
  /// **'Focus on the page'**
  String get captureFocusOnPage;

  /// No description provided for @captureHoldFocus.
  ///
  /// In en, this message translates to:
  /// **'Hold focus and exposure'**
  String get captureHoldFocus;

  /// No description provided for @captureZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get captureZoom;

  /// No description provided for @captureZoomValue.
  ///
  /// In en, this message translates to:
  /// **'{value}×'**
  String captureZoomValue(String value);

  /// No description provided for @captureImport.
  ///
  /// In en, this message translates to:
  /// **'Import pictures or PDFs'**
  String get captureImport;

  /// No description provided for @captureDone.
  ///
  /// In en, this message translates to:
  /// **'Done, save {count, plural, =1{1 page} other{{count} pages}}'**
  String captureDone(int count);

  /// No description provided for @captureDoneDocuments.
  ///
  /// In en, this message translates to:
  /// **'Done, {count, plural, =1{1 document} other{{count} documents}} saved'**
  String captureDoneDocuments(int count);

  /// No description provided for @captureDoneShort.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get captureDoneShort;

  /// No description provided for @captureUndoRemove.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get captureUndoRemove;

  /// No description provided for @captureRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from the scan'**
  String get captureRemoved;

  /// No description provided for @captureTrayNoPages.
  ///
  /// In en, this message translates to:
  /// **'No pages left in this scan. Undo is still offered'**
  String get captureTrayNoPages;

  /// No description provided for @captureCodesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 code found} other{{count} codes found}}'**
  String captureCodesFound(int count);

  /// No description provided for @captureTrayTitle.
  ///
  /// In en, this message translates to:
  /// **'This scan'**
  String get captureTrayTitle;

  /// No description provided for @captureTrayPages.
  ///
  /// In en, this message translates to:
  /// **'Show the {count, plural, =1{1 page} other{{count} pages}} of this scan'**
  String captureTrayPages(int count);

  /// No description provided for @captureTrayDocuments.
  ///
  /// In en, this message translates to:
  /// **'Show the {count, plural, =1{1 document} other{{count} documents}} of this scan'**
  String captureTrayDocuments(int count);

  /// No description provided for @captureTrayPagesStat.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get captureTrayPagesStat;

  /// No description provided for @captureTrayDocumentsStat.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get captureTrayDocumentsStat;

  /// No description provided for @captureTrayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing scanned yet'**
  String get captureTrayEmpty;

  /// No description provided for @captureTrayEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Pages you take appear here'**
  String get captureTrayEmptyMessage;

  /// No description provided for @captureTrayItem.
  ///
  /// In en, this message translates to:
  /// **'Item {number}'**
  String captureTrayItem(int number);

  /// No description provided for @captureTrayMade.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get captureTrayMade;

  /// No description provided for @captureTrayFacing.
  ///
  /// In en, this message translates to:
  /// **'Two pages'**
  String get captureTrayFacing;

  /// No description provided for @captureMoveEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get captureMoveEarlier;

  /// No description provided for @captureMoveLater.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get captureMoveLater;

  /// No description provided for @captureSaveFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Save the pages first?'**
  String get captureSaveFirstTitle;

  /// No description provided for @captureSaveFirst.
  ///
  /// In en, this message translates to:
  /// **'The ID card guide makes its own document. Your {count, plural, =1{1 page} other{{count} pages}} will be saved as a document first.'**
  String captureSaveFirst(int count);

  /// No description provided for @captureSaveFirstConfirm.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get captureSaveFirstConfirm;

  /// No description provided for @captureCardStepFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get captureCardStepFront;

  /// No description provided for @captureCardStepBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get captureCardStepBack;

  /// No description provided for @captureCardSteps.
  ///
  /// In en, this message translates to:
  /// **'ID card sides'**
  String get captureCardSteps;

  /// No description provided for @captureCardRetakeFront.
  ///
  /// In en, this message translates to:
  /// **'Retake the front'**
  String get captureCardRetakeFront;

  /// No description provided for @captureCardFrontTitle.
  ///
  /// In en, this message translates to:
  /// **'The card front is not saved yet'**
  String get captureCardFrontTitle;

  /// No description provided for @captureCardKeepFront.
  ///
  /// In en, this message translates to:
  /// **'Keep it as a page'**
  String get captureCardKeepFront;

  /// No description provided for @captureCardDiscardFront.
  ///
  /// In en, this message translates to:
  /// **'Discard the front'**
  String get captureCardDiscardFront;

  /// No description provided for @captureBookShutter.
  ///
  /// In en, this message translates to:
  /// **'Take two facing pages'**
  String get captureBookShutter;

  /// No description provided for @captureBookRightFirst.
  ///
  /// In en, this message translates to:
  /// **'Right page first'**
  String get captureBookRightFirst;

  /// No description provided for @captureBusinessShutter.
  ///
  /// In en, this message translates to:
  /// **'Take the business card'**
  String get captureBusinessShutter;

  /// No description provided for @captureBusinessHint.
  ///
  /// In en, this message translates to:
  /// **'Fit the card inside the frame'**
  String get captureBusinessHint;

  /// No description provided for @captureTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get captureTryAgain;

  /// No description provided for @captureImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get captureImportTitle;

  /// No description provided for @captureImportIntoScan.
  ///
  /// In en, this message translates to:
  /// **'Pictures are added to this scan. PDFs become their own documents.'**
  String get captureImportIntoScan;

  /// No description provided for @captureImportCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get captureImportCancel;

  /// No description provided for @captureImportPhotos.
  ///
  /// In en, this message translates to:
  /// **'From photos'**
  String get captureImportPhotos;

  /// No description provided for @captureImportFiles.
  ///
  /// In en, this message translates to:
  /// **'PDF files'**
  String get captureImportFiles;

  /// No description provided for @vaultFailureNameTaken.
  ///
  /// In en, this message translates to:
  /// **'A folder with this name is already there.'**
  String get vaultFailureNameTaken;

  /// No description provided for @vaultFailureTooDeep.
  ///
  /// In en, this message translates to:
  /// **'Folders can go only {depth} levels deep.'**
  String vaultFailureTooDeep(int depth);

  /// No description provided for @vaultFailureIntoItself.
  ///
  /// In en, this message translates to:
  /// **'A folder cannot go inside itself or inside a folder it holds.'**
  String get vaultFailureIntoItself;

  /// No description provided for @libraryNewFolderInside.
  ///
  /// In en, this message translates to:
  /// **'New folder inside {name}'**
  String libraryNewFolderInside(String name);

  /// No description provided for @libraryMoveFolder.
  ///
  /// In en, this message translates to:
  /// **'Move folder'**
  String get libraryMoveFolder;

  /// No description provided for @libraryMoveFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Move {name}'**
  String libraryMoveFolderTitle(String name);

  /// No description provided for @libraryTopLevel.
  ///
  /// In en, this message translates to:
  /// **'Top level'**
  String get libraryTopLevel;

  /// No description provided for @libraryMoveHere.
  ///
  /// In en, this message translates to:
  /// **'Move here'**
  String get libraryMoveHere;

  /// No description provided for @libraryShowInside.
  ///
  /// In en, this message translates to:
  /// **'Show folders inside {name}'**
  String libraryShowInside(String name);

  /// No description provided for @libraryFolderMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved {name} to {folder}'**
  String libraryFolderMoved(String name, String folder);

  /// No description provided for @libraryOpenFolder.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String libraryOpenFolder(String name);

  /// No description provided for @libraryFolderPath.
  ///
  /// In en, this message translates to:
  /// **'Folder path'**
  String get libraryFolderPath;

  /// No description provided for @librarySubfolderLabel.
  ///
  /// In en, this message translates to:
  /// **'Folder {name}, {count, plural, =0{no documents} =1{1 document} other{{count} documents}}'**
  String librarySubfolderLabel(String name, int count);

  /// No description provided for @libraryFolderCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 folder} other{{count} folders}}'**
  String libraryFolderCount(int count);

  /// No description provided for @libraryDeleteFolderHoldsAll.
  ///
  /// In en, this message translates to:
  /// **'The folder {name} holds {documents} and {folders}.'**
  String libraryDeleteFolderHoldsAll(
    String name,
    String documents,
    String folders,
  );

  /// No description provided for @libraryDeleteFolderMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move everything to {parent}'**
  String libraryDeleteFolderMoveUp(String parent);

  /// No description provided for @libraryDeleteFolderWithEverything.
  ///
  /// In en, this message translates to:
  /// **'Delete with everything inside'**
  String get libraryDeleteFolderWithEverything;

  /// No description provided for @libraryCannotHoldFolder.
  ///
  /// In en, this message translates to:
  /// **'Folders can go only {depth} levels deep'**
  String libraryCannotHoldFolder(int depth);

  /// No description provided for @libraryCannotGoInside.
  ///
  /// In en, this message translates to:
  /// **'A folder cannot go inside itself'**
  String get libraryCannotGoInside;

  /// No description provided for @libraryPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get libraryPinned;

  /// No description provided for @libraryPinnedMark.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get libraryPinnedMark;

  /// No description provided for @libraryPinnedLabel.
  ///
  /// In en, this message translates to:
  /// **'{label}, pinned'**
  String libraryPinnedLabel(String label);

  /// No description provided for @libraryPin.
  ///
  /// In en, this message translates to:
  /// **'Pin to top'**
  String get libraryPin;

  /// No description provided for @libraryUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get libraryUnpin;

  /// No description provided for @libraryPinCount.
  ///
  /// In en, this message translates to:
  /// **'Pin {count, plural, =1{1 document} other{{count} documents}} to top'**
  String libraryPinCount(int count);

  /// No description provided for @libraryUnpinCount.
  ///
  /// In en, this message translates to:
  /// **'Unpin {count, plural, =1{1 document} other{{count} documents}}'**
  String libraryUnpinCount(int count);

  /// No description provided for @libraryPinnedNotice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Pinned to top} other{{count} documents pinned to top}}'**
  String libraryPinnedNotice(int count);

  /// No description provided for @libraryUnpinnedNotice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Unpinned} other{{count} documents unpinned}}'**
  String libraryUnpinnedNotice(int count);

  /// No description provided for @documentToolPin.
  ///
  /// In en, this message translates to:
  /// **'Pin to top'**
  String get documentToolPin;

  /// No description provided for @documentToolUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get documentToolUnpin;

  /// No description provided for @capturePagesAll.
  ///
  /// In en, this message translates to:
  /// **'All pages'**
  String get capturePagesAll;

  /// No description provided for @captureDeletePage.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get captureDeletePage;

  /// No description provided for @captureCornersWhole.
  ///
  /// In en, this message translates to:
  /// **'Whole photo'**
  String get captureCornersWhole;

  /// No description provided for @captureCornersFindAgain.
  ///
  /// In en, this message translates to:
  /// **'Find edges again'**
  String get captureCornersFindAgain;

  /// No description provided for @captureCornersSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get captureCornersSave;

  /// No description provided for @captureCornersNoEdges.
  ///
  /// In en, this message translates to:
  /// **'No page edges were found in this photo.'**
  String get captureCornersNoEdges;

  /// No description provided for @captureCornersHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a corner or an edge until the outline fits the page.'**
  String get captureCornersHint;

  /// No description provided for @saveScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Save scan'**
  String get saveScanTitle;

  /// No description provided for @saveScanTile.
  ///
  /// In en, this message translates to:
  /// **'{title}, {pages}'**
  String saveScanTile(String title, String pages);

  /// No description provided for @saveScanFolderChip.
  ///
  /// In en, this message translates to:
  /// **'Folder: {name}'**
  String saveScanFolderChip(String name);

  /// No description provided for @saveScanFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Save in'**
  String get saveScanFolderTitle;

  /// No description provided for @saveScanLayoutChip.
  ///
  /// In en, this message translates to:
  /// **'ID card: {layout}'**
  String saveScanLayoutChip(String layout);

  /// No description provided for @saveScanLayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'ID card layout'**
  String get saveScanLayoutTitle;

  /// No description provided for @saveScanLayoutSheet.
  ///
  /// In en, this message translates to:
  /// **'Both sides on one sheet'**
  String get saveScanLayoutSheet;

  /// No description provided for @saveScanLayoutSides.
  ///
  /// In en, this message translates to:
  /// **'One side per page'**
  String get saveScanLayoutSides;

  /// No description provided for @saveScanLayoutFailed.
  ///
  /// In en, this message translates to:
  /// **'The card layout could not be changed.'**
  String get saveScanLayoutFailed;

  /// No description provided for @saveScanAddPages.
  ///
  /// In en, this message translates to:
  /// **'Add pages'**
  String get saveScanAddPages;

  /// No description provided for @saveScanSaveAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Save} other{Save {count} documents}}'**
  String saveScanSaveAll(int count);

  /// No description provided for @saveScanDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard these scans?'**
  String get saveScanDiscardTitle;

  /// No description provided for @saveScanDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Discarding removes the document you just scanned from this device. This can’t be undone.} other{Discarding removes the {count} documents you just scanned from this device. This can’t be undone.}}'**
  String saveScanDiscardMessage(int count);

  /// No description provided for @saveScanDiscardAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Discard 1 document} other{Discard {count} documents}}'**
  String saveScanDiscardAll(int count);

  /// No description provided for @saveScanEachPage.
  ///
  /// In en, this message translates to:
  /// **'Save each page as its own document'**
  String get saveScanEachPage;

  /// No description provided for @toolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsTitle;

  /// No description provided for @toolsSearch.
  ///
  /// In en, this message translates to:
  /// **'Find a tool'**
  String get toolsSearch;

  /// No description provided for @toolsSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get toolsSearchClear;

  /// No description provided for @toolsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No tool has that name'**
  String get toolsNoMatch;

  /// No description provided for @toolsRecent.
  ///
  /// In en, this message translates to:
  /// **'Opened lately'**
  String get toolsRecent;

  /// No description provided for @toolsFromDocuments.
  ///
  /// In en, this message translates to:
  /// **'From my documents'**
  String get toolsFromDocuments;

  /// No description provided for @toolsFromPhotos.
  ///
  /// In en, this message translates to:
  /// **'From photos'**
  String get toolsFromPhotos;

  /// No description provided for @toolsFromFiles.
  ///
  /// In en, this message translates to:
  /// **'From files'**
  String get toolsFromFiles;

  /// No description provided for @toolWatermark.
  ///
  /// In en, this message translates to:
  /// **'Watermark'**
  String get toolWatermark;

  /// No description provided for @toolWatermarkWords.
  ///
  /// In en, this message translates to:
  /// **'mark copy purpose text across overlay'**
  String get toolWatermarkWords;

  /// No description provided for @toolWatermarkAbout.
  ///
  /// In en, this message translates to:
  /// **'Writes a line of your text across every page of the PDF you share.'**
  String get toolWatermarkAbout;

  /// No description provided for @toolPassword.
  ///
  /// In en, this message translates to:
  /// **'Password for a PDF'**
  String get toolPassword;

  /// No description provided for @toolPasswordWords.
  ///
  /// In en, this message translates to:
  /// **'protect lock encrypt secure secret'**
  String get toolPasswordWords;

  /// No description provided for @toolPasswordAbout.
  ///
  /// In en, this message translates to:
  /// **'Shares the document as a PDF that opens only with the password you set.'**
  String get toolPasswordAbout;

  /// No description provided for @toolMakeSmaller.
  ///
  /// In en, this message translates to:
  /// **'Make the file smaller'**
  String get toolMakeSmaller;

  /// No description provided for @toolMakeSmallerWords.
  ///
  /// In en, this message translates to:
  /// **'compress shrink reduce size megabytes email'**
  String get toolMakeSmallerWords;

  /// No description provided for @toolMakeSmallerAbout.
  ///
  /// In en, this message translates to:
  /// **'Shares the document as a PDF that stays under the size you choose.'**
  String get toolMakeSmallerAbout;

  /// No description provided for @toolTextFileAbout.
  ///
  /// In en, this message translates to:
  /// **'Turns the words read from the pages into a text or Word file.'**
  String get toolTextFileAbout;

  /// No description provided for @toolLongPictureAbout.
  ///
  /// In en, this message translates to:
  /// **'Joins the pages into one tall picture for chats that show pictures better than PDFs.'**
  String get toolLongPictureAbout;

  /// No description provided for @toolPagesToPhotosAbout.
  ///
  /// In en, this message translates to:
  /// **'Adds each page to your photo library as its own picture.'**
  String get toolPagesToPhotosAbout;

  /// No description provided for @toolSignAbout.
  ///
  /// In en, this message translates to:
  /// **'Puts your signature on a page, drawn here or taken from a photo.'**
  String get toolSignAbout;

  /// No description provided for @toolEraseAbout.
  ///
  /// In en, this message translates to:
  /// **'Paints over stains, fingers and stray marks on a page.'**
  String get toolEraseAbout;

  /// No description provided for @toolBlackOutAbout.
  ///
  /// In en, this message translates to:
  /// **'Covers private parts with black boxes in a new copy that cannot be uncovered.'**
  String get toolBlackOutAbout;

  /// No description provided for @toolStampsAbout.
  ///
  /// In en, this message translates to:
  /// **'Places a word or a date on a page and turns it as you like.'**
  String get toolStampsAbout;

  /// No description provided for @toolMergeAbout.
  ///
  /// In en, this message translates to:
  /// **'Joins two or more documents into one, in the order you choose.'**
  String get toolMergeAbout;

  /// No description provided for @toolTakeOutPagesAbout.
  ///
  /// In en, this message translates to:
  /// **'Makes new documents from some pages of a longer one.'**
  String get toolTakeOutPagesAbout;

  /// No description provided for @toolReorderPagesAbout.
  ///
  /// In en, this message translates to:
  /// **'Shows every page so you can drag them into a new order.'**
  String get toolReorderPagesAbout;

  /// No description provided for @toolPrintAbout.
  ///
  /// In en, this message translates to:
  /// **'Sends the document to a printer this phone can reach.'**
  String get toolPrintAbout;

  /// No description provided for @toolsGroupLater.
  ///
  /// In en, this message translates to:
  /// **'More PDF tools'**
  String get toolsGroupLater;

  /// No description provided for @toolsGroupLaterDetail.
  ///
  /// In en, this message translates to:
  /// **'Not in Brick Scan. These will arrive with the Brick PDF app.'**
  String get toolsGroupLaterDetail;

  /// No description provided for @toolsLaterBadge.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get toolsLaterBadge;

  /// No description provided for @toolsLaterLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, coming soon, not available yet'**
  String toolsLaterLabel(String name);

  /// No description provided for @toolsLaterMessage.
  ///
  /// In en, this message translates to:
  /// **'This tool is not part of Brick Scan. It will arrive with the Brick PDF app.'**
  String get toolsLaterMessage;

  /// No description provided for @toolsLaterClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get toolsLaterClose;

  /// No description provided for @laterEditPdfText.
  ///
  /// In en, this message translates to:
  /// **'Edit text in a PDF'**
  String get laterEditPdfText;

  /// No description provided for @laterEditPdfTextWords.
  ///
  /// In en, this message translates to:
  /// **'change words typo rewrite'**
  String get laterEditPdfTextWords;

  /// No description provided for @laterFillForms.
  ///
  /// In en, this message translates to:
  /// **'Fill in forms'**
  String get laterFillForms;

  /// No description provided for @laterFillFormsWords.
  ///
  /// In en, this message translates to:
  /// **'form fields boxes tick application'**
  String get laterFillFormsWords;

  /// No description provided for @laterPdfToSheets.
  ///
  /// In en, this message translates to:
  /// **'PDF to spreadsheet or slides'**
  String get laterPdfToSheets;

  /// No description provided for @laterPdfToSheetsWords.
  ///
  /// In en, this message translates to:
  /// **'convert excel table presentation powerpoint'**
  String get laterPdfToSheetsWords;

  /// No description provided for @laterWordToPdf.
  ///
  /// In en, this message translates to:
  /// **'Word to PDF'**
  String get laterWordToPdf;

  /// No description provided for @laterWordToPdfWords.
  ///
  /// In en, this message translates to:
  /// **'convert docx document office letter'**
  String get laterWordToPdfWords;

  /// No description provided for @laterOpenDocumentToPdf.
  ///
  /// In en, this message translates to:
  /// **'OpenDocument to PDF'**
  String get laterOpenDocumentToPdf;

  /// No description provided for @laterOpenDocumentToPdfWords.
  ///
  /// In en, this message translates to:
  /// **'convert odt libreoffice openoffice writer'**
  String get laterOpenDocumentToPdfWords;

  /// No description provided for @laterRtfToPdf.
  ///
  /// In en, this message translates to:
  /// **'RTF to PDF'**
  String get laterRtfToPdf;

  /// No description provided for @laterRtfToPdfWords.
  ///
  /// In en, this message translates to:
  /// **'convert rich text format wordpad'**
  String get laterRtfToPdfWords;

  /// No description provided for @laterOldWordToPdf.
  ///
  /// In en, this message translates to:
  /// **'Old Word (.doc) files to PDF'**
  String get laterOldWordToPdf;

  /// No description provided for @laterOldWordToPdfWords.
  ///
  /// In en, this message translates to:
  /// **'convert legacy 97 2003 binary'**
  String get laterOldWordToPdfWords;

  /// No description provided for @laterOfficeToPdf.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheets and slides to PDF'**
  String get laterOfficeToPdf;

  /// No description provided for @laterOfficeToPdfWords.
  ///
  /// In en, this message translates to:
  /// **'convert excel powerpoint xlsx pptx office'**
  String get laterOfficeToPdfWords;

  /// No description provided for @laterComparePdfs.
  ///
  /// In en, this message translates to:
  /// **'Compare two PDFs'**
  String get laterComparePdfs;

  /// No description provided for @laterComparePdfsWords.
  ///
  /// In en, this message translates to:
  /// **'differences changes versions'**
  String get laterComparePdfsWords;

  /// No description provided for @laterRepairPdf.
  ///
  /// In en, this message translates to:
  /// **'Repair a PDF'**
  String get laterRepairPdf;

  /// No description provided for @laterRepairPdfWords.
  ///
  /// In en, this message translates to:
  /// **'fix damaged broken open'**
  String get laterRepairPdfWords;

  /// No description provided for @laterPageNumbers.
  ///
  /// In en, this message translates to:
  /// **'Page numbers'**
  String get laterPageNumbers;

  /// No description provided for @laterPageNumbersWords.
  ///
  /// In en, this message translates to:
  /// **'number count footer'**
  String get laterPageNumbersWords;

  /// No description provided for @laterHeadersFooters.
  ///
  /// In en, this message translates to:
  /// **'Headers and footers'**
  String get laterHeadersFooters;

  /// No description provided for @laterHeadersFootersWords.
  ///
  /// In en, this message translates to:
  /// **'top bottom running title'**
  String get laterHeadersFootersWords;

  /// No description provided for @laterBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Organise bookmarks'**
  String get laterBookmarks;

  /// No description provided for @laterBookmarksWords.
  ///
  /// In en, this message translates to:
  /// **'outline contents chapters'**
  String get laterBookmarksWords;

  /// No description provided for @laterUnlockPdf.
  ///
  /// In en, this message translates to:
  /// **'Unlock a PDF'**
  String get laterUnlockPdf;

  /// No description provided for @laterUnlockPdfWords.
  ///
  /// In en, this message translates to:
  /// **'remove password open protected'**
  String get laterUnlockPdfWords;

  /// No description provided for @toolsGroupScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get toolsGroupScan;

  /// No description provided for @toolsGroupBringIn.
  ///
  /// In en, this message translates to:
  /// **'Bring in'**
  String get toolsGroupBringIn;

  /// No description provided for @toolsGroupConvert.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get toolsGroupConvert;

  /// No description provided for @toolsGroupEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get toolsGroupEdit;

  /// No description provided for @toolsGroupUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get toolsGroupUtilities;

  /// No description provided for @toolScanPages.
  ///
  /// In en, this message translates to:
  /// **'Scan pages'**
  String get toolScanPages;

  /// No description provided for @toolScanPagesWords.
  ///
  /// In en, this message translates to:
  /// **'camera paper document photo capture'**
  String get toolScanPagesWords;

  /// No description provided for @toolIdCard.
  ///
  /// In en, this message translates to:
  /// **'ID card copy'**
  String get toolIdCard;

  /// No description provided for @toolIdCardWords.
  ///
  /// In en, this message translates to:
  /// **'identity licence passport both sides'**
  String get toolIdCardWords;

  /// No description provided for @toolBook.
  ///
  /// In en, this message translates to:
  /// **'Book pages'**
  String get toolBook;

  /// No description provided for @toolBookWords.
  ///
  /// In en, this message translates to:
  /// **'facing spread two pages magazine'**
  String get toolBookWords;

  /// No description provided for @toolBusinessCard.
  ///
  /// In en, this message translates to:
  /// **'Business card'**
  String get toolBusinessCard;

  /// No description provided for @toolBusinessCardWords.
  ///
  /// In en, this message translates to:
  /// **'contact visiting name card'**
  String get toolBusinessCardWords;

  /// No description provided for @toolImportPictures.
  ///
  /// In en, this message translates to:
  /// **'Import pictures'**
  String get toolImportPictures;

  /// No description provided for @toolImportPicturesWords.
  ///
  /// In en, this message translates to:
  /// **'photos gallery images files'**
  String get toolImportPicturesWords;

  /// No description provided for @toolImportPdfs.
  ///
  /// In en, this message translates to:
  /// **'Import PDFs'**
  String get toolImportPdfs;

  /// No description provided for @toolImportPdfsWords.
  ///
  /// In en, this message translates to:
  /// **'files open add'**
  String get toolImportPdfsWords;

  /// No description provided for @toolTextFile.
  ///
  /// In en, this message translates to:
  /// **'Text or Word file'**
  String get toolTextFile;

  /// No description provided for @toolTextFileWords.
  ///
  /// In en, this message translates to:
  /// **'convert export docx txt recognised words'**
  String get toolTextFileWords;

  /// No description provided for @toolSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get toolSign;

  /// No description provided for @toolSignWords.
  ///
  /// In en, this message translates to:
  /// **'signature autograph initials'**
  String get toolSignWords;

  /// No description provided for @toolErase.
  ///
  /// In en, this message translates to:
  /// **'Erase marks'**
  String get toolErase;

  /// No description provided for @toolEraseWords.
  ///
  /// In en, this message translates to:
  /// **'remove finger stain clean retouch'**
  String get toolEraseWords;

  /// No description provided for @toolBlackOut.
  ///
  /// In en, this message translates to:
  /// **'Black out'**
  String get toolBlackOut;

  /// No description provided for @toolBlackOutWords.
  ///
  /// In en, this message translates to:
  /// **'redact hide cover private'**
  String get toolBlackOutWords;

  /// No description provided for @toolStamps.
  ///
  /// In en, this message translates to:
  /// **'Text and date stamps'**
  String get toolStamps;

  /// No description provided for @toolStampsWords.
  ///
  /// In en, this message translates to:
  /// **'stamp label paid approved'**
  String get toolStampsWords;

  /// No description provided for @toolMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get toolMerge;

  /// No description provided for @toolMergeWords.
  ///
  /// In en, this message translates to:
  /// **'combine join documents together'**
  String get toolMergeWords;

  /// No description provided for @toolTakeOutPages.
  ///
  /// In en, this message translates to:
  /// **'Take out pages'**
  String get toolTakeOutPages;

  /// No description provided for @toolTakeOutPagesWords.
  ///
  /// In en, this message translates to:
  /// **'split extract separate divide'**
  String get toolTakeOutPagesWords;

  /// No description provided for @toolReorderPages.
  ///
  /// In en, this message translates to:
  /// **'Reorder pages'**
  String get toolReorderPages;

  /// No description provided for @toolReorderPagesWords.
  ///
  /// In en, this message translates to:
  /// **'arrange move sort order'**
  String get toolReorderPagesWords;

  /// No description provided for @toolPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get toolPrint;

  /// No description provided for @toolPrintWords.
  ///
  /// In en, this message translates to:
  /// **'printer paper copy'**
  String get toolPrintWords;

  /// No description provided for @toolLockApp.
  ///
  /// In en, this message translates to:
  /// **'Lock the app'**
  String get toolLockApp;

  /// No description provided for @toolLockAppWords.
  ///
  /// In en, this message translates to:
  /// **'privacy passcode face fingerprint security'**
  String get toolLockAppWords;

  /// No description provided for @toolTextToPdf.
  ///
  /// In en, this message translates to:
  /// **'Text file to PDF'**
  String get toolTextToPdf;

  /// No description provided for @toolTextToPdfWords.
  ///
  /// In en, this message translates to:
  /// **'convert txt notes plain words document'**
  String get toolTextToPdfWords;

  /// No description provided for @toolTextToPdfAbout.
  ///
  /// In en, this message translates to:
  /// **'Sets a plain text file on A4 or Letter pages, as your region uses, and keeps it as a document you can sign, mark and share.'**
  String get toolTextToPdfAbout;

  /// No description provided for @toolMarkdownToPdf.
  ///
  /// In en, this message translates to:
  /// **'Markdown to PDF'**
  String get toolMarkdownToPdf;

  /// No description provided for @toolMarkdownToPdfWords.
  ///
  /// In en, this message translates to:
  /// **'convert md notes headings lists tables readme'**
  String get toolMarkdownToPdfWords;

  /// No description provided for @toolMarkdownToPdfAbout.
  ///
  /// In en, this message translates to:
  /// **'Sets a Markdown file on pages with its headings, lists, tables and code, and keeps it as a document you can sign, mark and share.'**
  String get toolMarkdownToPdfAbout;

  /// No description provided for @toolsChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get toolsChooseFile;

  /// No description provided for @documentsImportTextFiles.
  ///
  /// In en, this message translates to:
  /// **'Text or Markdown files'**
  String get documentsImportTextFiles;

  /// No description provided for @textImportUntitled.
  ///
  /// In en, this message translates to:
  /// **'Imported text'**
  String get textImportUntitled;

  /// No description provided for @textImportTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 1 MB.'**
  String get textImportTooLarge;

  /// No description provided for @textImportNotText.
  ///
  /// In en, this message translates to:
  /// **'This file is not plain text.'**
  String get textImportNotText;

  /// No description provided for @textImportEmpty.
  ///
  /// In en, this message translates to:
  /// **'This file has no words in it.'**
  String get textImportEmpty;

  /// No description provided for @textImportCharacters.
  ///
  /// In en, this message translates to:
  /// **'This file has characters the built-in font cannot show.'**
  String get textImportCharacters;

  /// No description provided for @textImportTooLong.
  ///
  /// In en, this message translates to:
  /// **'This file would fill more than 500 pages.'**
  String get textImportTooLong;

  /// No description provided for @textImportTable.
  ///
  /// In en, this message translates to:
  /// **'A table in this file does not fit on a page.'**
  String get textImportTable;

  /// No description provided for @textImportAdviceTooBig.
  ///
  /// In en, this message translates to:
  /// **'Split it into smaller files first, then bring in each part.'**
  String get textImportAdviceTooBig;

  /// No description provided for @textImportAdviceNotText.
  ///
  /// In en, this message translates to:
  /// **'Save it as plain text in UTF-8 in the app that made it, then try again.'**
  String get textImportAdviceNotText;

  /// No description provided for @textImportAdviceEmpty.
  ///
  /// In en, this message translates to:
  /// **'Check that you chose the right file.'**
  String get textImportAdviceEmpty;

  /// No description provided for @textImportAdviceCharacters.
  ///
  /// In en, this message translates to:
  /// **'Latin, Greek and Cyrillic letters work. Emoji and other scripts do not yet. Take them out, or bring the file in as a PDF or a picture.'**
  String get textImportAdviceCharacters;

  /// No description provided for @textImportAdviceTable.
  ///
  /// In en, this message translates to:
  /// **'A table can have up to 8 columns and each row has to fit on one page. Make the table smaller and try again.'**
  String get textImportAdviceTable;

  /// No description provided for @toolsPickDocument.
  ///
  /// In en, this message translates to:
  /// **'Choose a document'**
  String get toolsPickDocument;

  /// No description provided for @toolsPickLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading documents'**
  String get toolsPickLoading;

  /// No description provided for @toolsPickSearch.
  ///
  /// In en, this message translates to:
  /// **'Search documents'**
  String get toolsPickSearch;

  /// No description provided for @toolsPickNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No document has that name'**
  String get toolsPickNoMatch;

  /// No description provided for @toolsPickNeedsPages.
  ///
  /// In en, this message translates to:
  /// **'Needs two or more pages'**
  String get toolsPickNeedsPages;

  /// No description provided for @toolsPickRow.
  ///
  /// In en, this message translates to:
  /// **'Choose {title}'**
  String toolsPickRow(String title);

  /// No description provided for @toolsPickRefused.
  ///
  /// In en, this message translates to:
  /// **'{title}, cannot be chosen: {reason}'**
  String toolsPickRefused(String title, String reason);

  /// No description provided for @toolsPickPage.
  ///
  /// In en, this message translates to:
  /// **'Choose a page'**
  String get toolsPickPage;

  /// No description provided for @toolsPickPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String toolsPickPageLabel(int number);

  /// No description provided for @toolLongPicture.
  ///
  /// In en, this message translates to:
  /// **'One long picture'**
  String get toolLongPicture;

  /// No description provided for @toolLongPictureWords.
  ///
  /// In en, this message translates to:
  /// **'stitch tall join pages image chat message screenshot'**
  String get toolLongPictureWords;

  /// No description provided for @longPictureTitle.
  ///
  /// In en, this message translates to:
  /// **'One long picture'**
  String get longPictureTitle;

  /// No description provided for @longPictureMaking.
  ///
  /// In en, this message translates to:
  /// **'Putting the pages together'**
  String get longPictureMaking;

  /// No description provided for @longPicturePages.
  ///
  /// In en, this message translates to:
  /// **'{chosen} of {total} pages'**
  String longPicturePages(int chosen, int total);

  /// No description provided for @longPictureGap.
  ///
  /// In en, this message translates to:
  /// **'Leave a thin gap between pages'**
  String get longPictureGap;

  /// No description provided for @longPictureWidth.
  ///
  /// In en, this message translates to:
  /// **'Picture width'**
  String get longPictureWidth;

  /// No description provided for @longPictureWidthStandard.
  ///
  /// In en, this message translates to:
  /// **'Sharp'**
  String get longPictureWidthStandard;

  /// No description provided for @longPictureWidthNarrow.
  ///
  /// In en, this message translates to:
  /// **'Smaller'**
  String get longPictureWidthNarrow;

  /// No description provided for @longPictureShare.
  ///
  /// In en, this message translates to:
  /// **'Share long picture'**
  String get longPictureShare;

  /// No description provided for @longPictureTooTall.
  ///
  /// In en, this message translates to:
  /// **'These pages make a picture too tall for photo apps to open. Choose fewer pages or the smaller width.'**
  String get longPictureTooTall;

  /// No description provided for @longPictureBusy.
  ///
  /// In en, this message translates to:
  /// **'This document is already being made into a long picture.'**
  String get longPictureBusy;

  /// No description provided for @longPictureNotWritten.
  ///
  /// In en, this message translates to:
  /// **'The picture could not be written. Free some space and try again.'**
  String get longPictureNotWritten;

  /// No description provided for @toolPagesToPhotos.
  ///
  /// In en, this message translates to:
  /// **'Pages to Photos'**
  String get toolPagesToPhotos;

  /// No description provided for @toolPagesToPhotosWords.
  ///
  /// In en, this message translates to:
  /// **'pictures images gallery camera roll save jpeg'**
  String get toolPagesToPhotosWords;

  /// No description provided for @pagesToPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Pages to Photos'**
  String get pagesToPhotosTitle;

  /// No description provided for @pagesToPhotosMessage.
  ///
  /// In en, this message translates to:
  /// **'Each page is added to Photos as its own picture, in page order. This document has {pages}.'**
  String pagesToPhotosMessage(String pages);

  /// No description provided for @pagesToPhotosWorking.
  ///
  /// In en, this message translates to:
  /// **'Adding pictures to Photos'**
  String get pagesToPhotosWorking;

  /// No description provided for @pagesToPhotosSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 picture added to Photos} other{{count} pictures added to Photos}}'**
  String pagesToPhotosSaved(int count);

  /// No description provided for @photoSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Add to Photos'**
  String get photoSaveAction;

  /// No description provided for @photoSaveExplainTitle.
  ///
  /// In en, this message translates to:
  /// **'Add pictures to Photos'**
  String get photoSaveExplainTitle;

  /// No description provided for @photoSaveExplainMessage.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan will ask for permission to add pictures to your photo library. It only adds the pictures you choose here. Pictures in Photos are no longer encrypted by Brick Scan.'**
  String get photoSaveExplainMessage;

  /// No description provided for @photoSaveExplainContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get photoSaveExplainContinue;

  /// No description provided for @photoSaveDenied.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan is not allowed to add to Photos. You can share the pictures instead, or allow it in the phone\'s settings.'**
  String get photoSaveDenied;

  /// No description provided for @photoSaveNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not every picture could be added to Photos.'**
  String get photoSaveNotSaved;

  /// No description provided for @librarySelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select {title}'**
  String librarySelectTitle(String title);

  /// No description provided for @documentCardTitle.
  ///
  /// In en, this message translates to:
  /// **'ID card {date}'**
  String documentCardTitle(DateTime date);

  /// No description provided for @saveScanFormatChip.
  ///
  /// In en, this message translates to:
  /// **'Format: {format}'**
  String saveScanFormatChip(String format);

  /// No description provided for @saveScanFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep and share as'**
  String get saveScanFormatTitle;

  /// No description provided for @saveScanFormatPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF with all pages'**
  String get saveScanFormatPdf;

  /// No description provided for @saveScanFormatPdfSides.
  ///
  /// In en, this message translates to:
  /// **'PDF with each side as a page'**
  String get saveScanFormatPdfSides;

  /// No description provided for @saveScanFormatPictures.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get saveScanFormatPictures;

  /// No description provided for @saveScanRemovePage.
  ///
  /// In en, this message translates to:
  /// **'Remove page {number}'**
  String saveScanRemovePage(int number);

  /// No description provided for @saveScanCompare.
  ///
  /// In en, this message translates to:
  /// **'Show without look'**
  String get saveScanCompare;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackRowHint.
  ///
  /// In en, this message translates to:
  /// **'Report a problem, suggest an idea or leave a review'**
  String get feedbackRowHint;

  /// No description provided for @feedbackLead.
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent until you pick where it goes, and you see the whole message first.'**
  String get feedbackLead;

  /// No description provided for @feedbackKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Kind of feedback'**
  String get feedbackKindLabel;

  /// No description provided for @feedbackKindProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get feedbackKindProblem;

  /// No description provided for @feedbackKindIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get feedbackKindIdea;

  /// No description provided for @feedbackKindReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get feedbackKindReview;

  /// No description provided for @feedbackRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Your rating, if you like'**
  String get feedbackRatingLabel;

  /// No description provided for @feedbackRatingValue.
  ///
  /// In en, this message translates to:
  /// **'{rating} of {most}'**
  String feedbackRatingValue(int rating, int most);

  /// No description provided for @feedbackAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get feedbackAreaLabel;

  /// No description provided for @feedbackAreaScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning'**
  String get feedbackAreaScanning;

  /// No description provided for @feedbackAreaIdCard.
  ///
  /// In en, this message translates to:
  /// **'ID card copy'**
  String get feedbackAreaIdCard;

  /// No description provided for @feedbackAreaEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing and looks'**
  String get feedbackAreaEditing;

  /// No description provided for @feedbackAreaSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get feedbackAreaSign;

  /// No description provided for @feedbackAreaText.
  ///
  /// In en, this message translates to:
  /// **'Text recognition'**
  String get feedbackAreaText;

  /// No description provided for @feedbackAreaExport.
  ///
  /// In en, this message translates to:
  /// **'Export and share'**
  String get feedbackAreaExport;

  /// No description provided for @feedbackAreaLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library and folders'**
  String get feedbackAreaLibrary;

  /// No description provided for @feedbackAreaImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get feedbackAreaImport;

  /// No description provided for @feedbackAreaTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get feedbackAreaTools;

  /// No description provided for @feedbackAreaSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get feedbackAreaSettings;

  /// No description provided for @feedbackAreaOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get feedbackAreaOther;

  /// No description provided for @feedbackAreaMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose what this is about.'**
  String get feedbackAreaMissing;

  /// No description provided for @feedbackDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get feedbackDescriptionLabel;

  /// No description provided for @feedbackHintProblem.
  ///
  /// In en, this message translates to:
  /// **'What went wrong, and what were you doing just before?'**
  String get feedbackHintProblem;

  /// No description provided for @feedbackHintIdea.
  ///
  /// In en, this message translates to:
  /// **'What would you like the app to do?'**
  String get feedbackHintIdea;

  /// No description provided for @feedbackHintReview.
  ///
  /// In en, this message translates to:
  /// **'What works well for you, and what does not?'**
  String get feedbackHintReview;

  /// No description provided for @feedbackDescriptionMissing.
  ///
  /// In en, this message translates to:
  /// **'Write a few words so we know what you mean.'**
  String get feedbackDescriptionMissing;

  /// No description provided for @feedbackCharacters.
  ///
  /// In en, this message translates to:
  /// **'{used} of {most} characters'**
  String feedbackCharacters(int used, int most);

  /// No description provided for @feedbackExpectedLabel.
  ///
  /// In en, this message translates to:
  /// **'What I expected, if you like'**
  String get feedbackExpectedLabel;

  /// No description provided for @feedbackExpectedHint.
  ///
  /// In en, this message translates to:
  /// **'What should have happened instead?'**
  String get feedbackExpectedHint;

  /// No description provided for @feedbackPicturesLabel.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get feedbackPicturesLabel;

  /// No description provided for @feedbackPicturesDetail.
  ///
  /// In en, this message translates to:
  /// **'Up to {most}. Open one to point at something.'**
  String feedbackPicturesDetail(int most);

  /// No description provided for @feedbackPicturesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {most}'**
  String feedbackPicturesCount(int count, int most);

  /// No description provided for @feedbackAddPicture.
  ///
  /// In en, this message translates to:
  /// **'Add a picture'**
  String get feedbackAddPicture;

  /// No description provided for @feedbackPictureLabel.
  ///
  /// In en, this message translates to:
  /// **'Picture {number}'**
  String feedbackPictureLabel(int number);

  /// No description provided for @feedbackMarkPicture.
  ///
  /// In en, this message translates to:
  /// **'Mark up picture {number}'**
  String feedbackMarkPicture(int number);

  /// No description provided for @feedbackRemovePicture.
  ///
  /// In en, this message translates to:
  /// **'Remove picture {number}'**
  String feedbackRemovePicture(int number);

  /// No description provided for @feedbackDeviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Device details'**
  String get feedbackDeviceLabel;

  /// No description provided for @feedbackDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Include device details'**
  String get feedbackDeviceTitle;

  /// No description provided for @feedbackDeviceOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Only what you wrote is sent.'**
  String get feedbackDeviceOff;

  /// No description provided for @feedbackDeviceOn.
  ///
  /// In en, this message translates to:
  /// **'On. Exactly the text below is added, nothing else.'**
  String get feedbackDeviceOn;

  /// No description provided for @feedbackMessageHeading.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan feedback'**
  String get feedbackMessageHeading;

  /// No description provided for @feedbackMessageKind.
  ///
  /// In en, this message translates to:
  /// **'Kind: {kind}'**
  String feedbackMessageKind(String kind);

  /// No description provided for @feedbackMessageArea.
  ///
  /// In en, this message translates to:
  /// **'About: {area}'**
  String feedbackMessageArea(String area);

  /// No description provided for @feedbackMessageRating.
  ///
  /// In en, this message translates to:
  /// **'Rating: {rating} of {most}'**
  String feedbackMessageRating(int rating, int most);

  /// No description provided for @feedbackMessageProblem.
  ///
  /// In en, this message translates to:
  /// **'What happened:'**
  String get feedbackMessageProblem;

  /// No description provided for @feedbackMessageIdea.
  ///
  /// In en, this message translates to:
  /// **'The idea:'**
  String get feedbackMessageIdea;

  /// No description provided for @feedbackMessageReview.
  ///
  /// In en, this message translates to:
  /// **'The review:'**
  String get feedbackMessageReview;

  /// No description provided for @feedbackMessageExpected.
  ///
  /// In en, this message translates to:
  /// **'What I expected:'**
  String get feedbackMessageExpected;

  /// No description provided for @feedbackMessagePictures.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 picture attached} other{{count} pictures attached}}'**
  String feedbackMessagePictures(int count);

  /// No description provided for @feedbackMessageDevice.
  ///
  /// In en, this message translates to:
  /// **'Device details:'**
  String get feedbackMessageDevice;

  /// No description provided for @feedbackDeviceApp.
  ///
  /// In en, this message translates to:
  /// **'App: {version} ({build})'**
  String feedbackDeviceApp(String version, String build);

  /// No description provided for @feedbackDeviceSystem.
  ///
  /// In en, this message translates to:
  /// **'System: {platform} {version}'**
  String feedbackDeviceSystem(String platform, String version);

  /// No description provided for @feedbackDeviceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language: {locale}'**
  String feedbackDeviceLanguage(String locale);

  /// No description provided for @feedbackDeviceTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size: {scale}x'**
  String feedbackDeviceTextSize(String scale);

  /// No description provided for @feedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'Brick Scan feedback: {kind}'**
  String feedbackSubject(String kind);

  /// No description provided for @feedbackCheck.
  ///
  /// In en, this message translates to:
  /// **'Check and send'**
  String get feedbackCheck;

  /// No description provided for @feedbackPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'This is what will be sent'**
  String get feedbackPreviewTitle;

  /// No description provided for @feedbackPreviewClose.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get feedbackPreviewClose;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackSendHint.
  ///
  /// In en, this message translates to:
  /// **'Opens the share sheet. You pick the app that sends it.'**
  String get feedbackSendHint;

  /// No description provided for @feedbackContactHint.
  ///
  /// In en, this message translates to:
  /// **'Send it to {address}'**
  String feedbackContactHint(String address);

  /// No description provided for @feedbackIssue.
  ///
  /// In en, this message translates to:
  /// **'Open an issue on the project page'**
  String get feedbackIssue;

  /// No description provided for @feedbackIssueHint.
  ///
  /// In en, this message translates to:
  /// **'Only the kind and a short title go in the link. The message is copied so you can paste it there. Pictures are not included.'**
  String get feedbackIssueHint;

  /// No description provided for @feedbackIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'{kind}: {area}'**
  String feedbackIssueTitle(String kind, String area);

  /// No description provided for @feedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Your feedback is on its way.'**
  String get feedbackSent;

  /// No description provided for @feedbackIssueSent.
  ///
  /// In en, this message translates to:
  /// **'Message copied. Paste it into the issue.'**
  String get feedbackIssueSent;

  /// No description provided for @feedbackFailureNotShared.
  ///
  /// In en, this message translates to:
  /// **'The share sheet could not be opened. Your feedback is still here, so you can try again.'**
  String get feedbackFailureNotShared;

  /// No description provided for @feedbackFailurePicture.
  ///
  /// In en, this message translates to:
  /// **'A picture could not be read. Try another one.'**
  String get feedbackFailurePicture;

  /// No description provided for @feedbackFailureFull.
  ///
  /// In en, this message translates to:
  /// **'You can attach up to {most} pictures.'**
  String feedbackFailureFull(int most);

  /// No description provided for @feedbackFailurePage.
  ///
  /// In en, this message translates to:
  /// **'The project page could not be opened. The message is copied, so you can paste it somewhere else.'**
  String get feedbackFailurePage;

  /// No description provided for @feedbackDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this feedback?'**
  String get feedbackDiscardTitle;

  /// No description provided for @feedbackDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'What you wrote has not been sent.'**
  String get feedbackDiscardMessage;

  /// No description provided for @feedbackDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get feedbackDiscard;

  /// No description provided for @feedbackKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get feedbackKeepEditing;

  /// No description provided for @feedbackMarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Point at it'**
  String get feedbackMarkTitle;

  /// No description provided for @feedbackMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get feedbackMarkDone;

  /// No description provided for @feedbackMarkHint.
  ///
  /// In en, this message translates to:
  /// **'Drag on the picture to draw.'**
  String get feedbackMarkHint;

  /// No description provided for @feedbackMarkCanvas.
  ///
  /// In en, this message translates to:
  /// **'Picture to mark up'**
  String get feedbackMarkCanvas;

  /// No description provided for @feedbackMarkShapes.
  ///
  /// In en, this message translates to:
  /// **'Shapes'**
  String get feedbackMarkShapes;

  /// No description provided for @feedbackMarkBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get feedbackMarkBox;

  /// No description provided for @feedbackMarkArrow.
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get feedbackMarkArrow;

  /// No description provided for @feedbackMarkHighlight.
  ///
  /// In en, this message translates to:
  /// **'Highlighter'**
  String get feedbackMarkHighlight;

  /// No description provided for @feedbackMarkInks.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get feedbackMarkInks;

  /// No description provided for @feedbackInkRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get feedbackInkRed;

  /// No description provided for @feedbackInkAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get feedbackInkAmber;

  /// No description provided for @feedbackInkBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get feedbackInkBlue;

  /// No description provided for @feedbackMarkUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo the last mark'**
  String get feedbackMarkUndo;

  /// No description provided for @feedbackMarkClear.
  ///
  /// In en, this message translates to:
  /// **'Remove all marks'**
  String get feedbackMarkClear;

  /// No description provided for @feedbackMarkCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No marks yet} =1{1 mark} other{{count} marks}}'**
  String feedbackMarkCount(int count);

  /// No description provided for @feedbackMarkMissing.
  ///
  /// In en, this message translates to:
  /// **'This picture is no longer attached.'**
  String get feedbackMarkMissing;

  /// No description provided for @lookWhiteboard.
  ///
  /// In en, this message translates to:
  /// **'Whiteboard'**
  String get lookWhiteboard;

  /// No description provided for @toolWhiteboard.
  ///
  /// In en, this message translates to:
  /// **'Whiteboard or slide'**
  String get toolWhiteboard;

  /// No description provided for @toolWhiteboardWords.
  ///
  /// In en, this message translates to:
  /// **'board marker lecture meeting presentation projector screen glare'**
  String get toolWhiteboardWords;

  /// No description provided for @addPagesCamera.
  ///
  /// In en, this message translates to:
  /// **'Take pictures'**
  String get addPagesCamera;

  /// No description provided for @addPagesPictures.
  ///
  /// In en, this message translates to:
  /// **'Choose pictures, added as they are'**
  String get addPagesPictures;

  /// No description provided for @libraryMoreForCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{More actions for 1 document} other{More actions for {count} documents}}'**
  String libraryMoreForCount(int count);

  /// No description provided for @selectionGroupSend.
  ///
  /// In en, this message translates to:
  /// **'Send out'**
  String get selectionGroupSend;

  /// No description provided for @selectionShareTogether.
  ///
  /// In en, this message translates to:
  /// **'Share or export together'**
  String get selectionShareTogether;

  /// No description provided for @selectionPrintAll.
  ///
  /// In en, this message translates to:
  /// **'Print them all'**
  String get selectionPrintAll;

  /// No description provided for @selectionPrintAllNote.
  ///
  /// In en, this message translates to:
  /// **'One print job for each document, in the order shown.'**
  String get selectionPrintAllNote;

  /// No description provided for @selectionPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add their pages to Photos'**
  String get selectionPhotos;

  /// No description provided for @selectionPhotosNote.
  ///
  /// In en, this message translates to:
  /// **'{pages}, each as its own picture.'**
  String selectionPhotosNote(String pages);

  /// No description provided for @selectionGroupCombine.
  ///
  /// In en, this message translates to:
  /// **'Combine'**
  String get selectionGroupCombine;

  /// No description provided for @selectionMergeInto.
  ///
  /// In en, this message translates to:
  /// **'Merge into one document'**
  String get selectionMergeInto;

  /// No description provided for @selectionMergeNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document, {pages}} other{{count} documents, {pages}}}'**
  String selectionMergeNote(int count, String pages);

  /// No description provided for @selectionGroupOrganise.
  ///
  /// In en, this message translates to:
  /// **'Organise'**
  String get selectionGroupOrganise;

  /// No description provided for @printManyTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Print 1 document} other{Print {count} documents}}'**
  String printManyTitle(int count);

  /// No description provided for @printManyStep.
  ///
  /// In en, this message translates to:
  /// **'Document {index} of {count}'**
  String printManyStep(int index, int count);

  /// No description provided for @printManySent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{sent} of 1 document sent to the printer.} other{{sent} of {count} documents sent to the printer.}}'**
  String printManySent(int sent, int count);

  /// No description provided for @printManyStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped at {title}. {sent} of {count} sent to the printer before it.'**
  String printManyStopped(String title, int sent, int count);

  /// No description provided for @documentsToPhotosMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Each page is added to Photos as its own picture, in page order. That is {pages}.} other{Each page of the {count} documents is added to Photos as its own picture, one document after another, in page order. That is {pages}.}}'**
  String documentsToPhotosMessage(int count, String pages);

  /// No description provided for @documentsToPhotosPartly.
  ///
  /// In en, this message translates to:
  /// **'{problem} Before that: {saved}.'**
  String documentsToPhotosPartly(String problem, String saved);

  /// No description provided for @libraryDragCount.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String libraryDragCount(int count);

  /// No description provided for @libraryDropNewFolder.
  ///
  /// In en, this message translates to:
  /// **'Into a new folder'**
  String get libraryDropNewFolder;

  /// No description provided for @libraryDropReleaseNewFolder.
  ///
  /// In en, this message translates to:
  /// **'Let go to name the new folder'**
  String get libraryDropReleaseNewFolder;

  /// No description provided for @libraryDropDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get libraryDropDelete;

  /// No description provided for @libraryDropReleaseDelete.
  ///
  /// In en, this message translates to:
  /// **'Let go to delete'**
  String get libraryDropReleaseDelete;

  /// No description provided for @libraryDropReleaseFolder.
  ///
  /// In en, this message translates to:
  /// **'Let go to move into {name}'**
  String libraryDropReleaseFolder(String name);

  /// No description provided for @librarySelectUpTo.
  ///
  /// In en, this message translates to:
  /// **'Select everything up to {title}'**
  String librarySelectUpTo(String title);

  /// No description provided for @libraryMoveSelectedInto.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Move the selected document into {name}} other{Move the {count} selected documents into {name}}}'**
  String libraryMoveSelectedInto(int count, String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
