import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @failedToStartService.
  ///
  /// In en, this message translates to:
  /// **'Failed to start service: {error}'**
  String failedToStartService(String error);

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found: {error}'**
  String pageNotFound(String error);

  /// No description provided for @usageDocsUrl.
  ///
  /// In en, this message translates to:
  /// **'https://github.com/x64BitWorm/BitHive/blob/main/USAGE.md'**
  String get usageDocsUrl;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyUrl.
  ///
  /// In en, this message translates to:
  /// **'https://github.com/x64BitWorm/BitHive/blob/main/PRIVACY.md'**
  String get privacyPolicyUrl;

  /// No description provided for @homeHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get homeHelp;

  /// No description provided for @homeSyncBack.
  ///
  /// In en, this message translates to:
  /// **'Sync Back'**
  String get homeSyncBack;

  /// No description provided for @homeLogs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get homeLogs;

  /// No description provided for @homeSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get homeSyncTitle;

  /// No description provided for @homeSyncEvery.
  ///
  /// In en, this message translates to:
  /// **'Every {period}\n{date}'**
  String homeSyncEvery(String period, String date);

  /// No description provided for @homeSyncNow.
  ///
  /// In en, this message translates to:
  /// **'sync now'**
  String get homeSyncNow;

  /// No description provided for @homeStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get homeStorageTitle;

  /// No description provided for @homeStorageInfo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} files}}\n{size}'**
  String homeStorageInfo(int count, String size);

  /// No description provided for @homeStorageSettings.
  ///
  /// In en, this message translates to:
  /// **'settings'**
  String get homeStorageSettings;

  /// No description provided for @homeLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get homeLocationsTitle;

  /// No description provided for @homeCannotLoadBackupProfile.
  ///
  /// In en, this message translates to:
  /// **'Cannot load backup profile'**
  String get homeCannotLoadBackupProfile;

  /// No description provided for @homeBackupProfileIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Backup profile is empty now'**
  String get homeBackupProfileIsEmpty;

  /// No description provided for @homeSyncStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting sync...'**
  String get homeSyncStarting;

  /// No description provided for @homeSyncInProgress.
  ///
  /// In en, this message translates to:
  /// **'Syncing now...\n{done}/{total} ({size})'**
  String homeSyncInProgress(int done, int total, String size);

  /// No description provided for @homeSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get homeSyncFailed;

  /// No description provided for @homeSyncCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sync completed'**
  String get homeSyncCompleted;

  /// No description provided for @homeAlreadySynced.
  ///
  /// In en, this message translates to:
  /// **'Already synced'**
  String get homeAlreadySynced;

  /// No description provided for @syncReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'What about sync?'**
  String get syncReminderTitle;

  /// No description provided for @syncReminderNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'No synchronization has been done yet'**
  String get syncReminderNeverSynced;

  /// No description provided for @syncReminderDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{No synchronization for {count} days}}'**
  String syncReminderDaysAgo(int count);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to BitHive!'**
  String get welcomeTitle;

  /// No description provided for @welcomeHiveNotFound.
  ///
  /// In en, this message translates to:
  /// **'Unable to find Hive in the same network'**
  String get welcomeHiveNotFound;

  /// No description provided for @welcomeAddressPrompt.
  ///
  /// In en, this message translates to:
  /// **'Do you have a specific address or domain? Enter it here'**
  String get welcomeAddressPrompt;

  /// No description provided for @welcomeAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'IP / Domain'**
  String get welcomeAddressLabel;

  /// No description provided for @welcomeIntro.
  ///
  /// In en, this message translates to:
  /// **'It allows you to securely backup data from your devices (Android) directly to your PC. Private, Free, Locally\n\nIf you already setup a Hive -\n1. Connect to same WiFi network as your PC with running Hive\n2. On PC, if you don\'t see the \"Adding devices\" heading, click \"Add Device\" button at top right corner\n3. Proceed with \"Connect to Hive\" button below\n\n'**
  String get welcomeIntro;

  /// No description provided for @welcomeOtherwisePlease.
  ///
  /// In en, this message translates to:
  /// **'Otherwise, please '**
  String get welcomeOtherwisePlease;

  /// No description provided for @welcomeSetupHiveFirst.
  ///
  /// In en, this message translates to:
  /// **'setup Hive first'**
  String get welcomeSetupHiveFirst;

  /// No description provided for @welcomeConnectToHive.
  ///
  /// In en, this message translates to:
  /// **'Connect to Hive'**
  String get welcomeConnectToHive;

  /// No description provided for @pairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Hive Pairing'**
  String get pairingTitle;

  /// No description provided for @pairingHint.
  ///
  /// In en, this message translates to:
  /// **'For a secure connection, please ensure your PC displays same emojis -'**
  String get pairingHint;

  /// No description provided for @pairingNotShowingTitle.
  ///
  /// In en, this message translates to:
  /// **'Is Hive not showing emojis?'**
  String get pairingNotShowingTitle;

  /// No description provided for @pairingNotShowingHint.
  ///
  /// In en, this message translates to:
  /// **'Make sure you click the \"+\" in the top right corner in Hive. Then click \"Deny\" here and try again.'**
  String get pairingNotShowingHint;

  /// No description provided for @pairingDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get pairingDeny;

  /// No description provided for @pairingConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get pairingConnect;

  /// No description provided for @pairingError.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String pairingError(String message);

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionsTitle;

  /// No description provided for @permissionsIntro.
  ///
  /// In en, this message translates to:
  /// **'For application to function correctly, permissions to read files, notifications and run in the background are required -'**
  String get permissionsIntro;

  /// No description provided for @permissionsBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery: No restrictions\noptional but recommended'**
  String get permissionsBattery;

  /// No description provided for @permissionsGrantFiles.
  ///
  /// In en, this message translates to:
  /// **'Grant files permission'**
  String get permissionsGrantFiles;

  /// No description provided for @permissionsGrantNotifications.
  ///
  /// In en, this message translates to:
  /// **'Grant notifications permission'**
  String get permissionsGrantNotifications;

  /// No description provided for @permissionsPowerManagementHint.
  ///
  /// In en, this message translates to:
  /// **'We recommend setting power management policy to \"no restrictions\" mode in the power consumption policy, as this interferes with background synchronization (especially on Redmi/Xiaomi)'**
  String get permissionsPowerManagementHint;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsBackgroundSync.
  ///
  /// In en, this message translates to:
  /// **'Background Sync'**
  String get settingsBackgroundSync;

  /// No description provided for @settingsReminderNotifications.
  ///
  /// In en, this message translates to:
  /// **'Reminder Notifications'**
  String get settingsReminderNotifications;

  /// No description provided for @settingsEncryption.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get settingsEncryption;

  /// No description provided for @settingsLeaveHive.
  ///
  /// In en, this message translates to:
  /// **'Leave Hive'**
  String get settingsLeaveHive;

  /// No description provided for @settingsLeaveHiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get settingsLeaveHiveTitle;

  /// No description provided for @settingsLeaveHiveMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to leave Hive on this device? Hive data will NOT be deleted.'**
  String get settingsLeaveHiveMessage;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'How to use it?'**
  String get helpTitle;

  /// No description provided for @helpBody.
  ///
  /// In en, this message translates to:
  /// **'For the app to create backups, your smartphone and computer only need to be on the same Wi-Fi network occasionally.\nYou don\'t even need to launch the app to initiate a backup — your device will automatically start it when it\'s time for the next sync.\nYou can configure backup folders from your computer running Hive.\n'**
  String get helpBody;

  /// No description provided for @helpReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more about usecases'**
  String get helpReadMore;

  /// No description provided for @logsTitle.
  ///
  /// In en, this message translates to:
  /// **'Application Logs'**
  String get logsTitle;

  /// No description provided for @logsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load logs: {message}'**
  String logsLoadFailed(String message);

  /// No description provided for @logsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No logs available yet.'**
  String get logsEmpty;

  /// No description provided for @encryptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get encryptionTitle;

  /// No description provided for @encryptionAddKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add key'**
  String get encryptionAddKeyTitle;

  /// No description provided for @encryptionAddKeyHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for auto generation'**
  String get encryptionAddKeyHelper;

  /// No description provided for @encryptionAddKeyHint.
  ///
  /// In en, this message translates to:
  /// **'id(4 bytes):key(32 bytes)'**
  String get encryptionAddKeyHint;

  /// No description provided for @encryptionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get encryptionAdd;

  /// No description provided for @encryptionExperimentalTitle.
  ///
  /// In en, this message translates to:
  /// **'Experimental feature!'**
  String get encryptionExperimentalTitle;

  /// No description provided for @encryptionExperimentalBody.
  ///
  /// In en, this message translates to:
  /// **'At the moment, encryption is applied only to file contents, not to file names'**
  String get encryptionExperimentalBody;

  /// No description provided for @encryptionKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'<ID:KEY> copied to clipboard! Share it to another bee via safe way'**
  String get encryptionKeyCopied;

  /// No description provided for @encryptionDeleteKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get encryptionDeleteKeyTitle;

  /// No description provided for @encryptionDeleteKeyMessage.
  ///
  /// In en, this message translates to:
  /// **'Once the key is deleted, you will no longer be able to use it to encrypt or decrypt data on this device'**
  String get encryptionDeleteKeyMessage;

  /// No description provided for @encryptionActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get encryptionActivate;

  /// No description provided for @encryptionDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get encryptionDisable;

  /// No description provided for @encryptionRestartTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart required'**
  String get encryptionRestartTitle;

  /// No description provided for @encryptionRestartBody.
  ///
  /// In en, this message translates to:
  /// **'The encryption key will be applied after the app restarts.'**
  String get encryptionRestartBody;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @exploreFilterByName.
  ///
  /// In en, this message translates to:
  /// **'Filter by name'**
  String get exploreFilterByName;

  /// No description provided for @exploreFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get exploreFilter;

  /// No description provided for @exploreShowLoaded.
  ///
  /// In en, this message translates to:
  /// **'Show Loaded'**
  String get exploreShowLoaded;

  /// No description provided for @exploreEntries.
  ///
  /// In en, this message translates to:
  /// **'{path} ({count, plural, other{{count} entries}})'**
  String exploreEntries(String path, int count);

  /// No description provided for @exploreBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get exploreBack;

  /// No description provided for @exploreShowTreeFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to show tree - {error}'**
  String exploreShowTreeFailed(String error);

  /// No description provided for @exploreDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to download - {error}'**
  String exploreDownloadFailed(String error);

  /// No description provided for @exploreWaitFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to wait - {error}'**
  String exploreWaitFailed(String error);

  /// No description provided for @instantShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Instant Share'**
  String get instantShareTitle;

  /// No description provided for @instantShareInProgress.
  ///
  /// In en, this message translates to:
  /// **'Sharing now...\n{done}/{total} ({size})'**
  String instantShareInProgress(int done, int total, String size);

  /// No description provided for @instantShareStarting.
  ///
  /// In en, this message translates to:
  /// **'Sharing...'**
  String get instantShareStarting;

  /// No description provided for @instantShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Sharing failed'**
  String get instantShareFailed;

  /// No description provided for @instantShareCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get instantShareCompleted;

  /// No description provided for @syncBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Back'**
  String get syncBackTitle;

  /// No description provided for @syncBackDescription.
  ///
  /// In en, this message translates to:
  /// **'All files from the specified date onwards will be copied from Hive to this device and placed according to backup settings rules.'**
  String get syncBackDescription;

  /// No description provided for @syncBackFilesAfter.
  ///
  /// In en, this message translates to:
  /// **'Files after {date}'**
  String syncBackFilesAfter(String date);

  /// No description provided for @syncBackRun.
  ///
  /// In en, this message translates to:
  /// **'Run Sync'**
  String get syncBackRun;

  /// No description provided for @durationWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 Week} other{{count} Weeks}}'**
  String durationWeeks(int count);

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 Day} other{{count} Days}}'**
  String durationDays(int count);

  /// No description provided for @durationDaysFractional.
  ///
  /// In en, this message translates to:
  /// **'{count} Days'**
  String durationDaysFractional(String count);

  /// No description provided for @monthJan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthJan;

  /// No description provided for @monthFeb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthFeb;

  /// No description provided for @monthMar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthMar;

  /// No description provided for @monthApr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthApr;

  /// No description provided for @monthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMay;

  /// No description provided for @monthJun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthJun;

  /// No description provided for @monthJul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthJul;

  /// No description provided for @monthAug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthAug;

  /// No description provided for @monthSep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthSep;

  /// No description provided for @monthOct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthOct;

  /// No description provided for @monthNov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthNov;

  /// No description provided for @monthDec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthDec;

  /// No description provided for @sizeZero.
  ///
  /// In en, this message translates to:
  /// **'0b'**
  String get sizeZero;

  /// No description provided for @sizeBytesValue.
  ///
  /// In en, this message translates to:
  /// **'{count}b'**
  String sizeBytesValue(int count);

  /// No description provided for @sizeValue.
  ///
  /// In en, this message translates to:
  /// **'{value}{unit}'**
  String sizeValue(String value, String unit);

  /// No description provided for @sizeUnitBytes.
  ///
  /// In en, this message translates to:
  /// **'b'**
  String get sizeUnitBytes;

  /// No description provided for @sizeUnitKilobytes.
  ///
  /// In en, this message translates to:
  /// **'Kb'**
  String get sizeUnitKilobytes;

  /// No description provided for @sizeUnitMegabytes.
  ///
  /// In en, this message translates to:
  /// **'Mb'**
  String get sizeUnitMegabytes;

  /// No description provided for @sizeUnitGigabytes.
  ///
  /// In en, this message translates to:
  /// **'Gb'**
  String get sizeUnitGigabytes;

  /// No description provided for @sizeUnitTerabytes.
  ///
  /// In en, this message translates to:
  /// **'Tb'**
  String get sizeUnitTerabytes;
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
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
