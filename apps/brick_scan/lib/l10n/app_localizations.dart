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
