// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get ok => 'ОК';

  @override
  String get apply => 'Применить';

  @override
  String get copy => 'Копировать';

  @override
  String get delete => 'Удалить';

  @override
  String failedToStartService(String error) {
    return 'Не удалось запустить службу: $error';
  }

  @override
  String pageNotFound(String error) {
    return 'Страница не найдена: $error';
  }

  @override
  String get usageDocsUrl =>
      'https://github.com/x64BitWorm/BitHive/blob/main/Docs/USAGE_RU.md';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get privacyPolicyUrl =>
      'https://github.com/x64BitWorm/BitHive/blob/main/Docs/PRIVACY_RU.md';

  @override
  String get homeHelp => 'Помощь';

  @override
  String get homeSyncBack => 'Синк на устройство';

  @override
  String get homeLogs => 'Журнал';

  @override
  String get homeSyncTitle => 'Статус';

  @override
  String homeSyncEvery(String period, String date) {
    return 'Раз в $period\n$date';
  }

  @override
  String get homeSyncNow => 'Запустить';

  @override
  String get homeStorageTitle => 'Выгружено';

  @override
  String homeStorageInfo(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0\n$size';
  }

  @override
  String get homeStorageSettings => 'настройки';

  @override
  String get homeLocationsTitle => 'Папки';

  @override
  String get homeCannotLoadBackupProfile =>
      'Не удалось загрузить профиль резервного копирования';

  @override
  String get homeBackupProfileIsEmpty =>
      'Профиль резервного копирования пока пуст';

  @override
  String get homeSyncStarting => 'Запуск синхронизации...';

  @override
  String homeSyncInProgress(int done, int total, String size) {
    return 'Идёт синк...\n$done/$total ($size)';
  }

  @override
  String get homeSyncFailed => 'Синк не удался';

  @override
  String get homeSyncCompleted => 'Синк завершен';

  @override
  String get homeAlreadySynced => 'Уже синхронизировано';

  @override
  String get syncReminderTitle => 'Как насчёт синхронизации?';

  @override
  String get syncReminderNeverSynced => 'Синхронизация ещё не выполнялась';

  @override
  String syncReminderDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Синхронизация не выполнялась уже $count дня',
      many: 'Синхронизация не выполнялась уже $count дней',
      few: 'Синхронизация не выполнялась уже $count дня',
      one: 'Синхронизация не выполнялась уже $count день',
    );
    return '$_temp0';
  }

  @override
  String get welcomeTitle => 'Добро пожаловать в BitHive!';

  @override
  String get welcomeHiveNotFound => 'Не удалось найти Hive в той же сети';

  @override
  String get welcomeAddressPrompt =>
      'Есть конкретный адрес или домен? Введите его здесь';

  @override
  String get welcomeAddressLabel => 'IP / домен';

  @override
  String get welcomeIntro =>
      'Приложение позволяет безопасно сохранять резервные копии данных с ваших устройств (Android) прямо на ваш ПК. Приватно, бесплатно, локально\n\nЕсли Hive уже настроен:\n1. Подключитесь к той же сети Wi-Fi, что и ПК с запущенным Hive\n2. На ПК, если заголовок «Добавление устройств» не отображается, нажмите кнопку «Добавить устройство» в правом верхнем углу\n3. Нажмите кнопку «Подключиться к Hive» ниже\n\n';

  @override
  String get welcomeOtherwisePlease => 'Иначе, пожалуйста, ';

  @override
  String get welcomeSetupHiveFirst => 'сначала настройте Hive';

  @override
  String get welcomeConnectToHive => 'Подключиться к Hive';

  @override
  String get pairingTitle => 'Сопряжение с Hive';

  @override
  String get pairingHint =>
      'Для безопасного подключения убедитесь, что на вашем ПК отображаются те же эмодзи:';

  @override
  String get pairingNotShowingTitle => 'Hive не отображает эмодзи?';

  @override
  String get pairingNotShowingHint =>
      'Убедитесь, что вы нажали «+» в правом верхнем углу в Hive. Затем нажмите «Отклонить» здесь и попробуйте снова.';

  @override
  String get pairingDeny => 'Отклонить';

  @override
  String get pairingConnect => 'Подключить';

  @override
  String pairingError(String message) {
    return 'Ошибка: $message';
  }

  @override
  String get permissionsTitle => 'Разрешения';

  @override
  String get permissionsIntro =>
      'Для корректной работы приложения требуются разрешения на чтение файлов, уведомления и работу в фоновом режиме:';

  @override
  String get permissionsBattery =>
      'Батарея: без ограничений\nнеобязательно, но рекомендуется';

  @override
  String get permissionsGrantFiles => 'Разрешить доступ к файлам';

  @override
  String get permissionsGrantNotifications => 'Разрешить уведомления';

  @override
  String get permissionsPowerManagementHint =>
      'Рекомендуем установить для политики энергосбережения режим «Без ограничений» в настройках энергопотребления, так как она мешает фоновой синхронизации (особенно на Redmi/Xiaomi)';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsBackgroundSync => 'Фоновая синхронизация';

  @override
  String get settingsReminderNotifications => 'Напоминания о синхронизации';

  @override
  String get settingsEncryption => 'Шифрование';

  @override
  String get settingsLeaveHive => 'Отключиться от Hive';

  @override
  String get settingsLeaveHiveTitle => 'Подтверждение';

  @override
  String get settingsLeaveHiveMessage =>
      'Вы хотите отключиться от Hive на этом устройстве? Данные Hive НЕ будут удалены.';

  @override
  String get helpTitle => 'Как этим пользоваться?';

  @override
  String get helpBody =>
      'Чтобы приложение создавало резервные копии, смартфону и компьютеру достаточно лишь иногда находиться в одной сети Wi-Fi.\nВам даже не нужно запускать приложение, чтобы начать резервное копирование — устройство автоматически запустит его, когда настанет время следующей синхронизации.\nПапки для резервного копирования можно настроить с компьютера, на котором запущен Hive.\n';

  @override
  String get helpReadMore => 'Подробнее о сценариях использования';

  @override
  String get logsTitle => 'Журнал приложения';

  @override
  String logsLoadFailed(String message) {
    return 'Не удалось загрузить журналы: $message';
  }

  @override
  String get logsEmpty => 'Журнал пока пуст.';

  @override
  String get encryptionTitle => 'Шифрование';

  @override
  String get encryptionAddKeyTitle => 'Добавить ключ';

  @override
  String get encryptionAddKeyHelper =>
      'Оставьте пустым для автоматической генерации';

  @override
  String get encryptionAddKeyHint => 'id(4 байта):ключ(32 байта)';

  @override
  String get encryptionAdd => 'Добавить';

  @override
  String get encryptionExperimentalTitle => 'Экспериментальная функция!';

  @override
  String get encryptionExperimentalBody =>
      'В настоящее время шифрование применяется только к содержимому файлов, а не к их именам';

  @override
  String get encryptionKeyCopied =>
      '<ID:KEY> скопирован в буфер обмена! Передайте его на другое устройство Bee безопасным способом';

  @override
  String get encryptionDeleteKeyTitle => 'Вы уверены?';

  @override
  String get encryptionDeleteKeyMessage =>
      'После удаления ключа вы больше не сможете использовать его для шифрования и расшифровки данных на этом устройстве';

  @override
  String get encryptionActivate => 'Активировать';

  @override
  String get encryptionDisable => 'Отключить';

  @override
  String get encryptionRestartTitle => 'Требуется перезапуск';

  @override
  String get encryptionRestartBody =>
      'Ключ шифрования будет применён после перезапуска приложения.';

  @override
  String get exploreTitle => 'Файлы на Hive';

  @override
  String get exploreFilterByName => 'Фильтр по имени';

  @override
  String get exploreFilter => 'Фильтр';

  @override
  String get exploreShowLoaded => 'Загруженные';

  @override
  String exploreEntries(String path, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return '$path ($_temp0)';
  }

  @override
  String get exploreBack => 'Назад';

  @override
  String exploreShowTreeFailed(String error) {
    return 'Не удалось показать список файлов - $error';
  }

  @override
  String exploreDownloadFailed(String error) {
    return 'Не удалось скачать - $error';
  }

  @override
  String exploreWaitFailed(String error) {
    return 'Ошибка ожидания скачивания - $error';
  }

  @override
  String get instantShareTitle => 'Быстрая отправка';

  @override
  String instantShareInProgress(int done, int total, String size) {
    return 'Идёт отправка...\n$done/$total ($size)';
  }

  @override
  String get instantShareStarting => 'Отправка...';

  @override
  String get instantShareFailed => 'Отправка не удалась';

  @override
  String get instantShareCompleted => 'Готово';

  @override
  String get syncBackTitle => 'Синк на устройство';

  @override
  String get syncBackDescription =>
      'Все файлы начиная с указанной даты будут скопированы с Hive на это устройство и размещены согласно правилам настроек резервного копирования.';

  @override
  String syncBackFilesAfter(String date) {
    return 'Файлы после $date';
  }

  @override
  String get syncBackRun => 'Запустить синхронизацию';

  @override
  String durationWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count недели',
      many: '$count недель',
      few: '$count недели',
      one: '$count неделю',
    );
    return '$_temp0';
  }

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String durationDaysFractional(String count) {
    return '$count дня';
  }

  @override
  String get monthJan => 'янв';

  @override
  String get monthFeb => 'фев';

  @override
  String get monthMar => 'мар';

  @override
  String get monthApr => 'апр';

  @override
  String get monthMay => 'мая';

  @override
  String get monthJun => 'июн';

  @override
  String get monthJul => 'июл';

  @override
  String get monthAug => 'авг';

  @override
  String get monthSep => 'сен';

  @override
  String get monthOct => 'окт';

  @override
  String get monthNov => 'ноя';

  @override
  String get monthDec => 'дек';

  @override
  String get sizeZero => '0 б';

  @override
  String sizeBytesValue(int count) {
    return '$count б';
  }

  @override
  String sizeValue(String value, String unit) {
    return '$value $unit';
  }

  @override
  String get sizeUnitBytes => 'б';

  @override
  String get sizeUnitKilobytes => 'Кб';

  @override
  String get sizeUnitMegabytes => 'Мб';

  @override
  String get sizeUnitGigabytes => 'Гб';

  @override
  String get sizeUnitTerabytes => 'Тб';
}
