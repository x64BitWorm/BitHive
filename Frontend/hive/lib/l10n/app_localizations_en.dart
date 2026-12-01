// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get trayOpen => 'Open';

  @override
  String get trayExit => 'Exit';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get confirmation => 'Confirmation';

  @override
  String get retry => 'Retry';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get helpTitle => 'Help';

  @override
  String get addDevice => 'Add device';

  @override
  String get select => 'Select';

  @override
  String get selectFolder => 'Select folder';

  @override
  String get directory => 'Directory';

  @override
  String get path => 'Path';

  @override
  String get addCustomPath => 'Add custom path';

  @override
  String freeSpaceGb(int count) {
    return '${count}Gb free';
  }

  @override
  String get timeNow => 'now';

  @override
  String minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '$count hour ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '$count day ago',
    );
    return '$_temp0';
  }

  @override
  String get errorContentPathNotSet => 'Content path not set';

  @override
  String get errorInternalPathEmpty => 'Internal path is empty';

  @override
  String get errorWifiInterface => 'Cannot detect wifi interface';

  @override
  String get errorStorageStatus => 'Cannot gather storage status';

  @override
  String get usageGuideUrl =>
      'https://github.com/x64BitWorm/BitHive/blob/main/USAGE.md';

  @override
  String get welcomeTitle => 'Welcome to BitHive!';

  @override
  String get welcomeIntro =>
      '\nIt seems that you running this program for first time. \n\nBitHive allows you to securely backup data from your Android devices directly to your PC. Private, Free, Locally\n';

  @override
  String get welcomeHowToUse => 'How can I use the app?';

  @override
  String get letsStart => 'Lets start';

  @override
  String get helpHowToUse => 'How to use it?';

  @override
  String get helpText =>
      '\nFor the app to create backups, your smartphone and computer only need to be on the same Wi-Fi network occasionally.\nYou don\'t even need to launch the app to initiate a backup — your device will automatically start it when it\'s time for the next sync.\nYou can configure backup folders in this app.\n';

  @override
  String get helpReadMore => 'Read more about usecases';

  @override
  String get creatingHiveTitle => 'Creating Hive';

  @override
  String get createHiveText =>
      'For first setup, you need to select folder where backup files will be saved';

  @override
  String get contentFolder => 'Content Folder';

  @override
  String get createHive => 'Create Hive';

  @override
  String get addingDevicesTitle => 'Adding devices';

  @override
  String get addDeviceText =>
      '\nCongrats! You created your hive. For adding new device -\n  1. Download android app\n  2. Continue connecting in app\n';

  @override
  String get androidAppPage => 'Android app page';

  @override
  String get beePairingTitle => 'Bee Pairing';

  @override
  String get pairingIncomingRequest =>
      'Incoming connection request from local network';

  @override
  String get pairingEmojisNotice =>
      'For a secure connection, please ensure your device displays the same emojis -';

  @override
  String beeIpIs(String ip) {
    return 'Bee IP is $ip';
  }

  @override
  String get deny => 'Deny';

  @override
  String get connect => 'Connect';

  @override
  String get hiveTitle => 'Hive';

  @override
  String get hiveFailedToStart => 'Hive failed to start';

  @override
  String get checkPortHint =>
      'Check that port 13817 is not in use by another application.';

  @override
  String get contentStorageUnavailable =>
      'Content storage device is unavailable';

  @override
  String get contentSizePrefix => 'Content Size - ';

  @override
  String get contentGbFilesPrefix => ' Gb, Files - ';

  @override
  String get contentDevicesPrefix => ', Devices - ';

  @override
  String get openContentFolder => 'Open Content Folder';

  @override
  String get addDeviceTooltip => 'Add Device';

  @override
  String get devicesList => 'Devices List';

  @override
  String get addFirstDevice => 'Add your first device!';

  @override
  String get connectAndroidHint =>
      'Connect your Android device to start backing up.';

  @override
  String get deviceNotFound => 'Device not found';

  @override
  String get deviceSettingsTitle => 'Device Settings';

  @override
  String get addedPrefix => 'Added - ';

  @override
  String get lastSyncPrefix => ', Last sync - ';

  @override
  String get locationsTitle => 'Locations';

  @override
  String get changeBackupFolderTooltip =>
      'You can change target content folder for this device to another one.\nFor safety reasons, please move content manually if needed';

  @override
  String changeBackupFolder(String folder) {
    return 'Change backup folder \"$folder\"';
  }

  @override
  String get generalTitle => 'General';

  @override
  String get deviceNameLabel => 'Device Name';

  @override
  String get backupPeriod => 'Backup Period';

  @override
  String get period1Day => '1 Day';

  @override
  String get period3Days => '3 Days';

  @override
  String get period1Week => '1 Week';

  @override
  String get period2Weeks => '2 Weeks';

  @override
  String get period1Month => '1 Month';

  @override
  String get fullContentAccess => 'Full content access';

  @override
  String get fullContentAccessTooltip =>
      'You will be able to view backed-up data from all connected devices on this device';

  @override
  String get backupContent => 'Backup content';

  @override
  String get backupContentTooltip =>
      'Whether to keep a second copy of the content on an additional storage device';

  @override
  String get kickDevice => 'Kick Device';

  @override
  String get kick => 'Kick';

  @override
  String kickDeviceConfirmation(String deviceLabel) {
    return 'Are you sure you want to kick \"$deviceLabel\"?\nThis device will lose access to the backup storage.\nBacked up files will not be deleted.';
  }

  @override
  String get deviceNameEmpty => 'Device name cannot be empty';

  @override
  String get folderMustBeInContentRoot =>
      'Selected folder has to be within content root folder';

  @override
  String get contentPath => 'Content Path';

  @override
  String get contentPathHint => 'Move content manually, if path changed';

  @override
  String get maxContentSizeGb => 'Max content size (GB)';

  @override
  String get maxContentSizeHint =>
      'Leave blank if you do not need to limit size';

  @override
  String get backupContentPath => 'Backup content path';

  @override
  String get backupContentPathHint => 'Second copy of content path (optional)';

  @override
  String get cleanTooltip =>
      'Delete \"InProgress\" files (.btat). Necessary after encryption keys changes on Bees';

  @override
  String get cleanConfirmation =>
      'All .btat files will be removed. This will not affect downloaded data. Continue?';

  @override
  String get clean => 'Clean';

  @override
  String get resetHive => 'Reset Hive';

  @override
  String get resetHiveConfirmation =>
      'Do you want to reset Hive? All devices and settings will be deleted and the app will return to its initial state. Hive content data will NOT be deleted.';

  @override
  String get saveAndRestart => 'Save & Restart';

  @override
  String get cleanStarting => 'Starting...';

  @override
  String get cleanCompleted => 'Completed!';
}
