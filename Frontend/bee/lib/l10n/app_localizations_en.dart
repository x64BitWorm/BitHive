// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get ok => 'OK';

  @override
  String get apply => 'Apply';

  @override
  String get copy => 'Copy';

  @override
  String get delete => 'Delete';

  @override
  String failedToStartService(String error) {
    return 'Failed to start service: $error';
  }

  @override
  String pageNotFound(String error) {
    return 'Page not found: $error';
  }

  @override
  String get usageDocsUrl =>
      'https://github.com/x64BitWorm/BitHive/blob/main/USAGE.md';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyUrl =>
      'https://github.com/x64BitWorm/BitHive/blob/main/PRIVACY.md';

  @override
  String get homeHelp => 'Help';

  @override
  String get homeSyncBack => 'Sync Back';

  @override
  String get homeLogs => 'Logs';

  @override
  String get homeSyncTitle => 'Sync';

  @override
  String homeSyncEvery(String period, String date) {
    return 'Every $period\n$date';
  }

  @override
  String get homeSyncNow => 'sync now';

  @override
  String get homeStorageTitle => 'Storage';

  @override
  String homeStorageInfo(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
    );
    return '$_temp0\n$size';
  }

  @override
  String get homeStorageSettings => 'settings';

  @override
  String get homeLocationsTitle => 'Locations';

  @override
  String get homeCannotLoadBackupProfile => 'Cannot load backup profile';

  @override
  String get homeBackupProfileIsEmpty => 'Backup profile is empty now';

  @override
  String get homeSyncStarting => 'Starting sync...';

  @override
  String homeSyncInProgress(int done, int total, String size) {
    return 'Syncing now...\n$done/$total ($size)';
  }

  @override
  String get homeSyncFailed => 'Sync failed';

  @override
  String get homeSyncCompleted => 'Sync completed';

  @override
  String get homeAlreadySynced => 'Already synced';

  @override
  String get syncReminderTitle => 'What about sync?';

  @override
  String get syncReminderNeverSynced => 'No synchronization has been done yet';

  @override
  String syncReminderDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No synchronization for $count days',
    );
    return '$_temp0';
  }

  @override
  String get welcomeTitle => 'Welcome to BitHive!';

  @override
  String get welcomeHiveNotFound => 'Unable to find Hive in the same network';

  @override
  String get welcomeAddressPrompt =>
      'Do you have a specific address or domain? Enter it here';

  @override
  String get welcomeAddressLabel => 'IP / Domain';

  @override
  String get welcomeIntro =>
      'It allows you to securely backup data from your devices (Android) directly to your PC. Private, Free, Locally\n\nIf you already setup a Hive -\n1. Connect to same WiFi network as your PC with running Hive\n2. On PC, if you don\'t see the \"Adding devices\" heading, click \"Add Device\" button at top right corner\n3. Proceed with \"Connect to Hive\" button below\n\n';

  @override
  String get welcomeOtherwisePlease => 'Otherwise, please ';

  @override
  String get welcomeSetupHiveFirst => 'setup Hive first';

  @override
  String get welcomeConnectToHive => 'Connect to Hive';

  @override
  String get pairingTitle => 'Hive Pairing';

  @override
  String get pairingHint =>
      'For a secure connection, please ensure your PC displays same emojis -';

  @override
  String get pairingNotShowingTitle => 'Is Hive not showing emojis?';

  @override
  String get pairingNotShowingHint =>
      'Make sure you click the \"+\" in the top right corner in Hive. Then click \"Deny\" here and try again.';

  @override
  String get pairingDeny => 'Deny';

  @override
  String get pairingConnect => 'Connect';

  @override
  String pairingError(String message) {
    return 'Error: $message';
  }

  @override
  String get permissionsTitle => 'Permissions';

  @override
  String get permissionsIntro =>
      'For application to function correctly, permissions to read files, notifications and run in the background are required -';

  @override
  String get permissionsBattery =>
      'Battery: No restrictions\noptional but recommended';

  @override
  String get permissionsGrantFiles => 'Grant files permission';

  @override
  String get permissionsGrantNotifications => 'Grant notifications permission';

  @override
  String get permissionsPowerManagementHint =>
      'We recommend setting power management policy to \"no restrictions\" mode in the power consumption policy, as this interferes with background synchronization (especially on Redmi/Xiaomi)';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsBackgroundSync => 'Background Sync';

  @override
  String get settingsReminderNotifications => 'Reminder Notifications';

  @override
  String get settingsEncryption => 'Encryption';

  @override
  String get settingsLeaveHive => 'Leave Hive';

  @override
  String get settingsLeaveHiveTitle => 'Confirmation';

  @override
  String get settingsLeaveHiveMessage =>
      'Do you want to leave Hive on this device? Hive data will NOT be deleted.';

  @override
  String get helpTitle => 'How to use it?';

  @override
  String get helpBody =>
      'For the app to create backups, your smartphone and computer only need to be on the same Wi-Fi network occasionally.\nYou don\'t even need to launch the app to initiate a backup — your device will automatically start it when it\'s time for the next sync.\nYou can configure backup folders from your computer running Hive.\n';

  @override
  String get helpReadMore => 'Read more about usecases';

  @override
  String get logsTitle => 'Application Logs';

  @override
  String logsLoadFailed(String message) {
    return 'Failed to load logs: $message';
  }

  @override
  String get logsEmpty => 'No logs available yet.';

  @override
  String get encryptionTitle => 'Encryption';

  @override
  String get encryptionAddKeyTitle => 'Add key';

  @override
  String get encryptionAddKeyHelper => 'Leave empty for auto generation';

  @override
  String get encryptionAddKeyHint => 'id(4 bytes):key(32 bytes)';

  @override
  String get encryptionAdd => 'Add';

  @override
  String get encryptionExperimentalTitle => 'Experimental feature!';

  @override
  String get encryptionExperimentalBody =>
      'At the moment, encryption is applied only to file contents, not to file names';

  @override
  String get encryptionKeyCopied =>
      '<ID:KEY> copied to clipboard! Share it to another bee via safe way';

  @override
  String get encryptionDeleteKeyTitle => 'Are you sure?';

  @override
  String get encryptionDeleteKeyMessage =>
      'Once the key is deleted, you will no longer be able to use it to encrypt or decrypt data on this device';

  @override
  String get encryptionActivate => 'Activate';

  @override
  String get encryptionDisable => 'Disable';

  @override
  String get encryptionRestartTitle => 'Restart required';

  @override
  String get encryptionRestartBody =>
      'The encryption key will be applied after the app restarts.';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get exploreFilterByName => 'Filter by name';

  @override
  String get exploreFilter => 'Filter';

  @override
  String get exploreShowLoaded => 'Show Loaded';

  @override
  String exploreEntries(String path, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
    );
    return '$path ($_temp0)';
  }

  @override
  String get exploreBack => 'Back';

  @override
  String exploreShowTreeFailed(String error) {
    return 'Unable to show tree - $error';
  }

  @override
  String exploreDownloadFailed(String error) {
    return 'Unable to download - $error';
  }

  @override
  String exploreWaitFailed(String error) {
    return 'Unable to wait - $error';
  }

  @override
  String get instantShareTitle => 'Instant Share';

  @override
  String instantShareInProgress(int done, int total, String size) {
    return 'Sharing now...\n$done/$total ($size)';
  }

  @override
  String get instantShareStarting => 'Sharing...';

  @override
  String get instantShareFailed => 'Sharing failed';

  @override
  String get instantShareCompleted => 'Completed';

  @override
  String get syncBackTitle => 'Sync Back';

  @override
  String get syncBackDescription =>
      'All files from the specified date onwards will be copied from Hive to this device and placed according to backup settings rules.';

  @override
  String syncBackFilesAfter(String date) {
    return 'Files after $date';
  }

  @override
  String get syncBackRun => 'Run Sync';

  @override
  String durationWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Weeks',
      one: '1 Week',
    );
    return '$_temp0';
  }

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Days',
      one: '1 Day',
    );
    return '$_temp0';
  }

  @override
  String durationDaysFractional(String count) {
    return '$count Days';
  }

  @override
  String get monthJan => 'Jan';

  @override
  String get monthFeb => 'Feb';

  @override
  String get monthMar => 'Mar';

  @override
  String get monthApr => 'Apr';

  @override
  String get monthMay => 'May';

  @override
  String get monthJun => 'Jun';

  @override
  String get monthJul => 'Jul';

  @override
  String get monthAug => 'Aug';

  @override
  String get monthSep => 'Sep';

  @override
  String get monthOct => 'Oct';

  @override
  String get monthNov => 'Nov';

  @override
  String get monthDec => 'Dec';

  @override
  String get sizeZero => '0b';

  @override
  String sizeBytesValue(int count) {
    return '${count}b';
  }

  @override
  String sizeValue(String value, String unit) {
    return '$value$unit';
  }

  @override
  String get sizeUnitBytes => 'b';

  @override
  String get sizeUnitKilobytes => 'Kb';

  @override
  String get sizeUnitMegabytes => 'Mb';

  @override
  String get sizeUnitGigabytes => 'Gb';

  @override
  String get sizeUnitTerabytes => 'Tb';
}
