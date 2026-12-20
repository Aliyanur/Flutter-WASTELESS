import 'package:flutter/material.dart' as m;

const _ru = <String, String>{
  'Settings': 'Настройки',
  'Dark theme': 'Тёмная тема',
  'Use dark surfaces throughout the app':
      'Использовать тёмное оформление приложения',
  'Daily sorting reminder': 'Ежедневное напоминание о сортировке',
  'A local reminder every day at 6:00 PM':
      'Локальное напоминание каждый день в 18:00',
  'Edit profile': 'Редактировать профиль',
  'Change your display name': 'Изменить отображаемое имя',
  'Privacy': 'Конфиденциальность',
  'Help & support': 'Помощь и поддержка',
  'About WASTELESS': 'О WASTELESS',
  'Onboarding': 'Знакомство с приложением',
  'Log out': 'Выйти',
  'Close': 'Закрыть',
  'Cancel': 'Отмена',
  'Save': 'Сохранить',
  'Delete': 'Удалить',
  'Next': 'Далее',
  'Skip': 'Пропустить',
  'Get started': 'Начать',
  'Camera': 'Камера',
  'Gallery': 'Галерея',
  'Remove': 'Убрать',
  'Change material': 'Изменить материал',
  'Detected material · Plastic': 'Определённый материал · Пластик',
  'Detected material · Paper': 'Определённый материал · Бумага',
  'Detected material · Glass': 'Определённый материал · Стекло',
  'Detected material · Metal': 'Определённый материал · Металл',
  'Detected material · Organic': 'Определённый материал · Органика',
  'Detected material · Textile': 'Определённый материал · Текстиль',
  'Detected material · Electronics': 'Определённый материал · Электроника',
  'Detected material · Other': 'Определённый материал · Другое',
  'You can correct the scan result.': 'Результат сканирования можно изменить.',
  'Find a reuse idea': 'Найти идею повторного использования',
  'Show sorting instructions': 'Показать правила сортировки',
  'Show safe disposal advice': 'Показать безопасный способ утилизации',
  'See recommendations': 'Посмотреть рекомендации',
  'Confirm material': 'Подтвердите материал',
  'Choose the category that best fits your item.':
      'Выберите категорию, которая лучше всего подходит предмету.',
  'Scan your waste': 'Сканируйте отходы',
  'Take a photo or select a material manually.':
      'Сделайте фото или выберите материал вручную.',
  'Add an item photo': 'Добавьте фото предмета',
  'Choose an action': 'Выберите действие',
  'Explore ideas': 'Посмотреть идеи',
  'Open recycling guide': 'Открыть справочник сортировки',
  'Save action': 'Сохранить действие',
  'Saving…': 'Сохранение…',
  'Eco Impact': 'Эковлияние',
  'Week': 'Неделя',
  'Month': 'Месяц',
  'View history': 'История действий',
  'Recycling guide': 'Справочник сортировки',
  'No materials found.': 'Материалы не найдены.',
  'Find collection points': 'Найти пункты приёма',
  'Favorites': 'Избранное',
  'No matching ideas. Try another filter.':
      'Идеи не найдены. Попробуйте другой фильтр.',
  'Recycling map': 'Карта пунктов приёма',
  'Directions': 'Маршрут',
  'Use my location': 'Использовать моё местоположение',
  'Waste history': 'История отходов',
  'No matching actions yet.': 'Подходящих действий пока нет.',
  'Delete this record?': 'Удалить эту запись?',
  'Its points will also be removed.': 'Баллы за неё тоже будут удалены.',
  'Project details': 'Подробнее об идее',
  'Materials': 'Материалы',
  'Steps': 'Шаги',
  'Remove favorite': 'Убрать из избранного',
  'Save favorite': 'В избранное',
  'Mark complete': 'Отметить выполненным',
  'Log in': 'Войти',
  'Register': 'Регистрация',
  'Forgot password?': 'Забыли пароль?',
  'Password recovery': 'Восстановление пароля',
  'Home': 'Главная',
  'Explore': 'Идеи',
  'Profile': 'Профиль',
  'Scan': 'Сканировать',
  'History': 'История',
  'Map': 'Карта',
  'Language': 'Язык',
  'English': 'Английский',
  'Русский': 'Русский',
  'Challenges': 'Задания',
  'Preferences': 'Параметры',
  'Personalize your local experience.': 'Настройте приложение под себя.',
  'Your local WASTELESS profile.': 'Ваш профиль WASTELESS на этом устройстве.',
  'Learn how to sort common household materials.':
      'Узнайте, как сортировать бытовые отходы.',
  'Track the positive impact of your actions.':
      'Следите за пользой ваших действий.',
  'Give everyday items another life.': 'Дайте привычным вещам вторую жизнь.',
  'Find nearby collection points.': 'Найдите ближайшие пункты приёма.',
  'View your activity chart': 'Посмотреть график активности',
  'Explore more': 'Откройте больше',
  'Your saved actions will appear here.':
      'Сохранённые действия появятся здесь.',
  'Your WASTELESS account': 'Ваш аккаунт WASTELESS',
  'Sign in to save your profile and Eco Points.':
      'Войдите, чтобы сохранять профиль и баллы Eco Points.',
  'Your account is stored on this device.':
      'Данные аккаунта защищены Firebase.',
  'What did you do with this item?': 'Что вы сделали с этим предметом?',
};

class Text extends m.StatelessWidget {
  const Text(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textDirection,
    this.locale,
    this.strutStyle,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.semanticsLabel,
  });
  final String data;
  final m.TextStyle? style;
  final m.TextAlign? textAlign;
  final int? maxLines;
  final m.TextOverflow? overflow;
  final bool? softWrap;
  final m.TextDirection? textDirection;
  final m.Locale? locale;
  final m.StrutStyle? strutStyle;
  final m.TextWidthBasis? textWidthBasis;
  final m.TextHeightBehavior? textHeightBehavior;
  final m.Color? selectionColor;
  final String? semanticsLabel;

  @override
  m.Widget build(m.BuildContext context) {
    final value = localize(context, data);
    return m.Text(
      value,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textDirection: textDirection,
      locale: locale,
      strutStyle: strutStyle,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      semanticsLabel: semanticsLabel,
    );
  }
}

String localize(m.BuildContext context, String value) =>
    m.Localizations.localeOf(context).languageCode == 'ru'
    ? (_ru[value] ?? value)
    : value;
