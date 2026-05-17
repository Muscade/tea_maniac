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

  @override
  String get collectionTitle => 'Коллекция';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элементов',
      few: '$count элемента',
      one: '1 элемент',
      zero: 'Нет элементов',
    );
    return '$_temp0';
  }

  @override
  String get sortBy => 'Сортировка';

  @override
  String get filterBy => 'Фильтр';

  @override
  String get noItems => 'Коллекция пуста';

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get searchHint => 'Поиск по коллекции…';

  @override
  String get addTitle => 'Добавить пакетик';

  @override
  String get editTitle => 'Редактировать';

  @override
  String get fieldName => 'Название';

  @override
  String get fieldBrand => 'Бренд';

  @override
  String get fieldTeaType => 'Тип чая';

  @override
  String get fieldCountry => 'Страна';

  @override
  String get fieldQuantity => 'Количество';

  @override
  String get fieldNotes => 'Заметки';

  @override
  String get saveButton => 'Сохранить';

  @override
  String get photoRequired => 'Фото обязательно';

  @override
  String get offlinePhotoWarning => 'Загрузка фото требует подключения';

  @override
  String get aiAutofillButton => 'Заполнить с AI';

  @override
  String get deleteConfirmTitle => 'Удалить пакетик?';

  @override
  String get deleteConfirmBody => 'Это действие нельзя отменить.';

  @override
  String get deleteButton => 'Удалить';

  @override
  String get cancelButton => 'Отмена';

  @override
  String get updateSuccess => 'Изменения сохранены';

  @override
  String get deleteSuccess => 'Пакетик удалён';

  @override
  String get signIn => 'Войти';

  @override
  String get signOut => 'Выйти';

  @override
  String get signInWithGoogle => 'Войти через Google';

  @override
  String get requestTrade => 'Предложить обмен';

  @override
  String get tradeMessage => 'Сообщение (необязательно)';

  @override
  String get submitProposal => 'Отправить предложение';

  @override
  String get proposalSent => 'Предложение отправлено';

  @override
  String get languageLabel => 'Язык';

  @override
  String get themeLabel => 'Тема';

  @override
  String get publicCatalogue => 'Публичный каталог';

  @override
  String get exportCollection => 'Экспорт коллекции';

  @override
  String get aiAnalysing => 'Анализирую…';

  @override
  String get aiAutofillSuccess => 'Поля заполнены — проверьте и отредактируйте';

  @override
  String get aiAutofillTimeout => 'AI не ответил — заполните вручную';

  @override
  String get aiAutofillOffline => 'AI требует подключения к сети';

  @override
  String get aiAutofillError => 'Ошибка AI — заполните вручную';

  @override
  String get userManagement => 'Управление пользователями';

  @override
  String get grantAdmin => 'Назначить администратором';

  @override
  String get revokeAdmin => 'Отозвать права администратора';

  @override
  String get unreadProposals => 'Непрочитанные предложения';

  @override
  String get proposalStatusPending => 'Ожидает';

  @override
  String get proposalStatusAccepted => 'Принято';

  @override
  String get proposalStatusDeclined => 'Отклонено';

  @override
  String get proposalStatusCounterOffered => 'Встречное предложение';

  @override
  String get updateProposalStatus => 'Обновить статус';

  @override
  String get adminReplyLabel => 'Ответ администратора';

  @override
  String get adminReplyHint => 'Введите ответ…';

  @override
  String get proposalUpdated => 'Статус предложения обновлён';

  @override
  String get referenceData => 'Справочники';

  @override
  String get brandsTab => 'Бренды';

  @override
  String get tagsTab => 'Теги';

  @override
  String get addBrand => 'Добавить бренд';

  @override
  String get editBrand => 'Редактировать бренд';

  @override
  String get deleteBrand => 'Удалить бренд';

  @override
  String brandInUse(int count) {
    return 'Используется в $count записях — удаление невозможно';
  }

  @override
  String get addTag => 'Добавить тег';

  @override
  String get editTag => 'Редактировать тег';

  @override
  String get deleteTag => 'Удалить тег';

  @override
  String tagInUse(int count) {
    return 'Используется в $count записях — удаление невозможно';
  }

  @override
  String get brandName => 'Название бренда';

  @override
  String get brandCountry => 'Страна';

  @override
  String get brandWebsite => 'Сайт';

  @override
  String get tagName => 'Название тега';

  @override
  String get tagColor => 'Цвет';
}
