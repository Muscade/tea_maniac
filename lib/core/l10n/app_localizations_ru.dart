// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Коллекция чая';

  @override
  String get actionSave => 'Сохранить';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get actionEdit => 'Редактировать';

  @override
  String get actionAdd => 'Добавить';

  @override
  String get actionSearch => 'Поиск';

  @override
  String get actionClose => 'Закрыть';

  @override
  String get actionConfirm => 'Подтвердить';

  @override
  String get actionRetry => 'Повторить';

  @override
  String get loading => 'Загрузка…';

  @override
  String get errorGeneric => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get offlineMessage => 'Нет подключения к интернету';

  @override
  String get offlinePhotoMessage =>
      'Загрузка фото требует подключения. Заполните поля сейчас и сохраните при наличии сети.';

  @override
  String get offlineNewEntryMessage =>
      'Добавление новых записей требует подключения к интернету.';
}
