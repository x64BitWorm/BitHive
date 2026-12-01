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

  /// No description provided for @trayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get trayOpen;

  /// No description provided for @trayExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get trayExit;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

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

  /// No description provided for @confirmation.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get confirmation;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpTitle;

  /// No description provided for @addDevice.
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get addDevice;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selectFolder.
  ///
  /// In en, this message translates to:
  /// **'Select folder'**
  String get selectFolder;

  /// No description provided for @directory.
  ///
  /// In en, this message translates to:
  /// **'Directory'**
  String get directory;

  /// No description provided for @path.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get path;

  /// No description provided for @addCustomPath.
  ///
  /// In en, this message translates to:
  /// **'Add custom path'**
  String get addCustomPath;

  /// No description provided for @freeSpaceGb.
  ///
  /// In en, this message translates to:
  /// **'{count}Gb free'**
  String freeSpaceGb(int count);

  /// No description provided for @timeNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get timeNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} hour ago} other{{count} hours ago}}'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @errorContentPathNotSet.
  ///
  /// In en, this message translates to:
  /// **'Content path not set'**
  String get errorContentPathNotSet;

  /// No description provided for @errorInternalPathEmpty.
  ///
  /// In en, this message translates to:
  /// **'Internal path is empty'**
  String get errorInternalPathEmpty;

  /// No description provided for @errorWifiInterface.
  ///
  /// In en, this message translates to:
  /// **'Cannot detect wifi interface'**
  String get errorWifiInterface;

  /// No description provided for @errorStorageStatus.
  ///
  /// In en, this message translates to:
  /// **'Cannot gather storage status'**
  String get errorStorageStatus;

  /// No description provided for @usageGuideUrl.
  ///
  /// In en, this message translates to:
  /// **'https://github.com/x64BitWorm/BitHive/blob/main/USAGE.md'**
  String get usageGuideUrl;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to BitHive!'**
  String get welcomeTitle;

  /// No description provided for @welcomeIntro.
  ///
  /// In en, this message translates to:
  /// **'\nIt seems that you running this program for first time. \n\nBitHive allows you to securely backup data from your Android devices directly to your PC. Private, Free, Locally\n'**
  String get welcomeIntro;

  /// No description provided for @welcomeHowToUse.
  ///
  /// In en, this message translates to:
  /// **'How can I use the app?'**
  String get welcomeHowToUse;

  /// No description provided for @letsStart.
  ///
  /// In en, this message translates to:
  /// **'Lets start'**
  String get letsStart;

  /// No description provided for @helpHowToUse.
  ///
  /// In en, this message translates to:
  /// **'How to use it?'**
  String get helpHowToUse;

  /// No description provided for @helpText.
  ///
  /// In en, this message translates to:
  /// **'\nFor the app to create backups, your smartphone and computer only need to be on the same Wi-Fi network occasionally.\nYou don\'t even need to launch the app to initiate a backup — your device will automatically start it when it\'s time for the next sync.\nYou can configure backup folders in this app.\n'**
  String get helpText;

  /// No description provided for @helpReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more about usecases'**
  String get helpReadMore;

  /// No description provided for @creatingHiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Creating Hive'**
  String get creatingHiveTitle;

  /// No description provided for @createHiveText.
  ///
  /// In en, this message translates to:
  /// **'For first setup, you need to select folder where backup files will be saved'**
  String get createHiveText;

  /// No description provided for @contentFolder.
  ///
  /// In en, this message translates to:
  /// **'Content Folder'**
  String get contentFolder;

  /// No description provided for @createHive.
  ///
  /// In en, this message translates to:
  /// **'Create Hive'**
  String get createHive;

  /// No description provided for @addingDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Adding devices'**
  String get addingDevicesTitle;

  /// No description provided for @addDeviceText.
  ///
  /// In en, this message translates to:
  /// **'\nCongrats! You created your hive. For adding new device -\n  1. Download android app\n  2. Continue connecting in app\n'**
  String get addDeviceText;

  /// No description provided for @androidAppPage.
  ///
  /// In en, this message translates to:
  /// **'Android app page'**
  String get androidAppPage;

  /// No description provided for @beePairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Bee Pairing'**
  String get beePairingTitle;

  /// No description provided for @pairingIncomingRequest.
  ///
  /// In en, this message translates to:
  /// **'Incoming connection request from local network'**
  String get pairingIncomingRequest;

  /// No description provided for @pairingEmojisNotice.
  ///
  /// In en, this message translates to:
  /// **'For a secure connection, please ensure your device displays the same emojis -'**
  String get pairingEmojisNotice;

  /// No description provided for @beeIpIs.
  ///
  /// In en, this message translates to:
  /// **'Bee IP is {ip}'**
  String beeIpIs(String ip);

  /// No description provided for @deny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get deny;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @hiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Hive'**
  String get hiveTitle;

  /// No description provided for @hiveFailedToStart.
  ///
  /// In en, this message translates to:
  /// **'Hive failed to start'**
  String get hiveFailedToStart;

  /// No description provided for @checkPortHint.
  ///
  /// In en, this message translates to:
  /// **'Check that port 13817 is not in use by another application.'**
  String get checkPortHint;

  /// No description provided for @contentStorageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Content storage device is unavailable'**
  String get contentStorageUnavailable;

  /// No description provided for @contentSizePrefix.
  ///
  /// In en, this message translates to:
  /// **'Content Size - '**
  String get contentSizePrefix;

  /// No description provided for @contentGbFilesPrefix.
  ///
  /// In en, this message translates to:
  /// **' Gb, Files - '**
  String get contentGbFilesPrefix;

  /// No description provided for @contentDevicesPrefix.
  ///
  /// In en, this message translates to:
  /// **', Devices - '**
  String get contentDevicesPrefix;

  /// No description provided for @openContentFolder.
  ///
  /// In en, this message translates to:
  /// **'Open Content Folder'**
  String get openContentFolder;

  /// No description provided for @addDeviceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Device'**
  String get addDeviceTooltip;

  /// No description provided for @devicesList.
  ///
  /// In en, this message translates to:
  /// **'Devices List'**
  String get devicesList;

  /// No description provided for @addFirstDevice.
  ///
  /// In en, this message translates to:
  /// **'Add your first device!'**
  String get addFirstDevice;

  /// No description provided for @connectAndroidHint.
  ///
  /// In en, this message translates to:
  /// **'Connect your Android device to start backing up.'**
  String get connectAndroidHint;

  /// No description provided for @deviceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Device not found'**
  String get deviceNotFound;

  /// No description provided for @deviceSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Device Settings'**
  String get deviceSettingsTitle;

  /// No description provided for @addedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Added - '**
  String get addedPrefix;

  /// No description provided for @lastSyncPrefix.
  ///
  /// In en, this message translates to:
  /// **', Last sync - '**
  String get lastSyncPrefix;

  /// No description provided for @locationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locationsTitle;

  /// No description provided for @changeBackupFolderTooltip.
  ///
  /// In en, this message translates to:
  /// **'You can change target content folder for this device to another one.\nFor safety reasons, please move content manually if needed'**
  String get changeBackupFolderTooltip;

  /// No description provided for @changeBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Change backup folder \"{folder}\"'**
  String changeBackupFolder(String folder);

  /// No description provided for @generalTitle.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalTitle;

  /// No description provided for @deviceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Device Name'**
  String get deviceNameLabel;

  /// No description provided for @backupPeriod.
  ///
  /// In en, this message translates to:
  /// **'Backup Period'**
  String get backupPeriod;

  /// No description provided for @period1Day.
  ///
  /// In en, this message translates to:
  /// **'1 Day'**
  String get period1Day;

  /// No description provided for @period3Days.
  ///
  /// In en, this message translates to:
  /// **'3 Days'**
  String get period3Days;

  /// No description provided for @period1Week.
  ///
  /// In en, this message translates to:
  /// **'1 Week'**
  String get period1Week;

  /// No description provided for @period2Weeks.
  ///
  /// In en, this message translates to:
  /// **'2 Weeks'**
  String get period2Weeks;

  /// No description provided for @period1Month.
  ///
  /// In en, this message translates to:
  /// **'1 Month'**
  String get period1Month;

  /// No description provided for @fullContentAccess.
  ///
  /// In en, this message translates to:
  /// **'Full content access'**
  String get fullContentAccess;

  /// No description provided for @fullContentAccessTooltip.
  ///
  /// In en, this message translates to:
  /// **'You will be able to view backed-up data from all connected devices on this device'**
  String get fullContentAccessTooltip;

  /// No description provided for @backupContent.
  ///
  /// In en, this message translates to:
  /// **'Backup content'**
  String get backupContent;

  /// No description provided for @backupContentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Whether to keep a second copy of the content on an additional storage device'**
  String get backupContentTooltip;

  /// No description provided for @kickDevice.
  ///
  /// In en, this message translates to:
  /// **'Kick Device'**
  String get kickDevice;

  /// No description provided for @kick.
  ///
  /// In en, this message translates to:
  /// **'Kick'**
  String get kick;

  /// No description provided for @kickDeviceConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to kick \"{deviceLabel}\"?\nThis device will lose access to the backup storage.\nBacked up files will not be deleted.'**
  String kickDeviceConfirmation(String deviceLabel);

  /// No description provided for @deviceNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Device name cannot be empty'**
  String get deviceNameEmpty;

  /// No description provided for @folderMustBeInContentRoot.
  ///
  /// In en, this message translates to:
  /// **'Selected folder has to be within content root folder'**
  String get folderMustBeInContentRoot;

  /// No description provided for @contentPath.
  ///
  /// In en, this message translates to:
  /// **'Content Path'**
  String get contentPath;

  /// No description provided for @contentPathHint.
  ///
  /// In en, this message translates to:
  /// **'Move content manually, if path changed'**
  String get contentPathHint;

  /// No description provided for @maxContentSizeGb.
  ///
  /// In en, this message translates to:
  /// **'Max content size (GB)'**
  String get maxContentSizeGb;

  /// No description provided for @maxContentSizeHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank if you do not need to limit size'**
  String get maxContentSizeHint;

  /// No description provided for @backupContentPath.
  ///
  /// In en, this message translates to:
  /// **'Backup content path'**
  String get backupContentPath;

  /// No description provided for @backupContentPathHint.
  ///
  /// In en, this message translates to:
  /// **'Second copy of content path (optional)'**
  String get backupContentPathHint;

  /// No description provided for @cleanTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete \"InProgress\" files (.btat). Necessary after encryption keys changes on Bees'**
  String get cleanTooltip;

  /// No description provided for @cleanConfirmation.
  ///
  /// In en, this message translates to:
  /// **'All .btat files will be removed. This will not affect downloaded data. Continue?'**
  String get cleanConfirmation;

  /// No description provided for @clean.
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get clean;

  /// No description provided for @resetHive.
  ///
  /// In en, this message translates to:
  /// **'Reset Hive'**
  String get resetHive;

  /// No description provided for @resetHiveConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Do you want to reset Hive? All devices and settings will be deleted and the app will return to its initial state. Hive content data will NOT be deleted.'**
  String get resetHiveConfirmation;

  /// No description provided for @saveAndRestart.
  ///
  /// In en, this message translates to:
  /// **'Save & Restart'**
  String get saveAndRestart;

  /// No description provided for @cleanStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting...'**
  String get cleanStarting;

  /// No description provided for @cleanCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed!'**
  String get cleanCompleted;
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
