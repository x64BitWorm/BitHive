// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get trayOpen => 'Открыть';

  @override
  String get trayExit => 'Выход';

  @override
  String get ok => 'ОК';

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get confirmation => 'Подтверждение';

  @override
  String get retry => 'Повторить';

  @override
  String get save => 'Сохранить';

  @override
  String get close => 'Закрыть';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get helpTitle => 'Помощь';

  @override
  String get addDevice => 'Добавить устройство';

  @override
  String get select => 'Выбрать';

  @override
  String get selectFolder => 'Выбрать папку';

  @override
  String get directory => 'Каталог';

  @override
  String get path => 'Путь';

  @override
  String get addCustomPath => 'Добавить свой путь';

  @override
  String freeSpaceGb(int count) {
    return '$count ГБ свободно';
  }

  @override
  String get timeNow => 'сейчас';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты назад',
      many: '$count минут назад',
      few: '$count минуты назад',
      one: '$count минуту назад',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа назад',
      many: '$count часов назад',
      few: '$count часа назад',
      one: '$count час назад',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String get errorContentPathNotSet => 'Папка с контентом не указана';

  @override
  String get errorInternalPathEmpty => 'Внутренний путь пуст';

  @override
  String get errorWifiInterface => 'Не удалось определить Wi-Fi-интерфейс';

  @override
  String get errorStorageStatus => 'Не удалось получить сведения о хранилище';

  @override
  String get usageGuideUrl =>
      'https://github.com/x64BitWorm/BitHive/blob/main/Docs/USAGE_RU.md';

  @override
  String get welcomeTitle => 'Добро пожаловать в BitHive!';

  @override
  String get welcomeIntro =>
      '\nПохоже, вы запускаете эту программу впервые.\n\nBitHive позволяет безопасно создавать резервные копии данных с ваших Android-устройств прямо на вашем ПК. Приватно, бесплатно, локально\n';

  @override
  String get welcomeHowToUse => 'Как пользоваться приложением?';

  @override
  String get letsStart => 'Начать';

  @override
  String get helpHowToUse => 'Как этим пользоваться?';

  @override
  String get helpText =>
      '\nЧтобы приложение создавало резервные копии, вашему смартфону и компьютеру достаточно лишь иногда находиться в одной сети Wi-Fi.\nВам даже не нужно запускать приложение, чтобы начать резервное копирование — ваше устройство автоматически начнёт его, когда наступит время следующей синхронизации.\nПапки для резервного копирования можно настроить в этом приложении.\n';

  @override
  String get helpReadMore => 'Подробнее о сценариях использования';

  @override
  String get creatingHiveTitle => 'Создание Hive';

  @override
  String get createHiveText =>
      'Для первичной настройки необходимо выбрать папку, в которой будут сохраняться файлы резервных копий';

  @override
  String get contentFolder => 'Папка с контентом';

  @override
  String get createHive => 'Создать Hive';

  @override
  String get addingDevicesTitle => 'Добавление устройств';

  @override
  String get addDeviceText =>
      '\nПоздравляем! Вы создали свой Hive. Чтобы добавить новое устройство:\n  1. Скачайте Android-приложение\n  2. Продолжите подключение в приложении\n';

  @override
  String get androidAppPage => 'Страница Android-приложения';

  @override
  String get beePairingTitle => 'Сопряжение с Bee';

  @override
  String get pairingIncomingRequest =>
      'Входящий запрос на подключение из локальной сети';

  @override
  String get pairingEmojisNotice =>
      'Для безопасного подключения убедитесь, что на вашем устройстве отображаются те же эмодзи —';

  @override
  String beeIpIs(String ip) {
    return 'IP-адрес Bee: $ip';
  }

  @override
  String get deny => 'Отклонить';

  @override
  String get connect => 'Подключить';

  @override
  String get hiveTitle => 'Hive';

  @override
  String get hiveFailedToStart => 'Не удалось запустить Hive';

  @override
  String get checkPortHint =>
      'Проверьте, что порт 13817 не используется другим приложением.';

  @override
  String get contentStorageUnavailable =>
      'Устройство хранения контента недоступно';

  @override
  String get contentSizePrefix => 'Размер контента — ';

  @override
  String get contentGbFilesPrefix => ' ГБ, файлов — ';

  @override
  String get contentDevicesPrefix => ', устройств — ';

  @override
  String get openContentFolder => 'Открыть папку с контентом';

  @override
  String get addDeviceTooltip => 'Добавить устройство';

  @override
  String get devicesList => 'Список устройств';

  @override
  String get addFirstDevice => 'Добавьте своё первое устройство!';

  @override
  String get connectAndroidHint =>
      'Подключите Android-устройство, чтобы начать резервное копирование.';

  @override
  String get deviceNotFound => 'Устройство не найдено';

  @override
  String get deviceSettingsTitle => 'Настройки устройства';

  @override
  String get addedPrefix => 'Добавлено — ';

  @override
  String get lastSyncPrefix => ', последняя синхронизация — ';

  @override
  String get locationsTitle => 'Расположения';

  @override
  String get changeBackupFolderTooltip =>
      'Вы можете изменить целевую папку с контентом для этого устройства на другую.\nИз соображений безопасности при необходимости переместите контент вручную';

  @override
  String changeBackupFolder(String folder) {
    return 'Изменить папку резервной копии «$folder»';
  }

  @override
  String get generalTitle => 'Общие';

  @override
  String get deviceNameLabel => 'Имя устройства';

  @override
  String get backupPeriod => 'Период синхронизации';

  @override
  String get period1Day => '1 день';

  @override
  String get period3Days => '3 дня';

  @override
  String get period1Week => '1 неделя';

  @override
  String get period2Weeks => '2 недели';

  @override
  String get period1Month => '1 месяц';

  @override
  String get fullContentAccess => 'Полный доступ к контенту';

  @override
  String get fullContentAccessTooltip =>
      'На этом устройстве вы сможете просматривать данные из резервных копий всех подключённых устройств';

  @override
  String get backupContent => 'Резервное копирование контента';

  @override
  String get backupContentTooltip =>
      'Хранить ли вторую копию контента на дополнительном устройстве хранения';

  @override
  String get kickDevice => 'Отключить устройство';

  @override
  String get kick => 'Отключить';

  @override
  String kickDeviceConfirmation(String deviceLabel) {
    return 'Вы уверены, что хотите отключить устройство «$deviceLabel»?\nЭто устройство потеряет доступ к хранилищу резервных копий.\nФайлы из резервных копий удалены не будут.';
  }

  @override
  String get deviceNameEmpty => 'Имя устройства не может быть пустым';

  @override
  String get folderMustBeInContentRoot =>
      'Выбранная папка должна находиться внутри корневой папки с контентом';

  @override
  String get contentPath => 'Папка с контентом';

  @override
  String get contentPathHint =>
      'Переместите контент вручную, если папка изменилась';

  @override
  String get maxContentSizeGb => 'Максимальный размер контента (ГБ)';

  @override
  String get maxContentSizeHint =>
      'Оставьте пустым, если не нужно ограничивать размер';

  @override
  String get backupContentPath => 'Папка для резервной копии';

  @override
  String get backupContentPathHint =>
      'Вторая копия папки с контентом (необязательно)';

  @override
  String get cleanTooltip =>
      'Удалить файлы «InProgress» (.btat). Необходимо после смены ключей шифрования на устройствах Bee';

  @override
  String get cleanConfirmation =>
      'Все файлы .btat будут удалены. Это не повлияет на загруженные данные. Продолжить?';

  @override
  String get clean => 'Очистить';

  @override
  String get resetHive => 'Сбросить Hive';

  @override
  String get resetHiveConfirmation =>
      'Вы хотите сбросить Hive? Все устройства и настройки будут удалены, и приложение вернётся в исходное состояние. Данные контента Hive удалены НЕ будут.';

  @override
  String get saveAndRestart => 'Сохранить и перезапустить';

  @override
  String get cleanStarting => 'Запуск...';

  @override
  String get cleanCompleted => 'Готово!';
}
