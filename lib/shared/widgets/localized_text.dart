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
  'Open camera': 'Открыть камеру',
  'Choose photo': 'Выбрать фото',
  'Remove photo': 'Удалить фото',
  'Photograph one item. We’ll identify it and suggest the next step.':
      'Сфотографируйте один предмет. Мы определим его и предложим следующий шаг.',
  'This photo does not clearly show a reusable item.':
      'На фото не удалось чётко распознать предмет для сортировки.',
  'Try a closer, well-lit photo of one item, or choose a category manually.':
      'Сделайте более чёткое фото одного предмета при хорошем освещении или выберите категорию вручную.',
  'This photo could not be analyzed.': 'Не удалось проанализировать фото.',
  'Try another image or choose a category manually.':
      'Попробуйте другое фото или выберите категорию вручную.',
  'Active': 'Активные',
  'Completed': 'Завершённые',
  'Complete challenge': 'Завершить задание',
  'Reuse one container': 'Повторно используйте контейнер',
  'Sort food scraps': 'Отсортируйте пищевые отходы',
  'Sort five paper items': 'Отсортируйте пять бумажных предметов',
  'Give one item a second life': 'Дайте одной вещи вторую жизнь',
  'Daily · +20 Eco Points': 'Ежедневное · +20 Eco Points',
  'Daily · +15 Eco Points': 'Ежедневное · +15 Eco Points',
  'Weekly · +50 Eco Points': 'Еженедельное · +50 Eco Points',
  'Weekly · +40 Eco Points': 'Еженедельное · +40 Eco Points',
  'Follow the steps, complete a small action and collect Eco Points.':
      'Выполните небольшое действие по шагам и получите Eco Points.',
  'Your completed challenges will appear here.':
      'Здесь появятся завершённые задания.',
  'Could not save progress. Try again.':
      'Не удалось сохранить прогресс. Попробуйте ещё раз.',
  'Take profile photo': 'Сделать фото профиля',
  'Choose from gallery': 'Выбрать из галереи',
  'Remove profile photo': 'Удалить фото профиля',
  'Change profile photo': 'Изменить фото профиля',
  'Items tracked': 'Добавлено предметов',
  'Items reused': 'Повторно использовано',
  'Items recycled': 'Отправлено на переработку',
  'Saved ideas': 'Идей в избранном',
  'Could not save the profile photo. Try again.':
      'Не удалось сохранить фото профиля. Попробуйте ещё раз.',
  'Choose a clean container you already have and use it again.':
      'Возьмите чистый контейнер, который уже есть дома, и используйте его снова.',
  'Rinse a jar, bottle or food container.':
      'Промойте банку, бутылку или пищевой контейнер.',
  'Use it to store food, stationery or small household items.':
      'Храните в нём продукты, канцелярию или мелкие бытовые вещи.',
  'Log the reuse in Scan or Waste history.':
      'Запишите повторное использование в сканере или истории отходов.',
  'Keep food scraps separate so they can be composted where accepted.':
      'Собирайте пищевые отходы отдельно для компостирования, если его принимают.',
  'Use a small container for fruit and vegetable scraps.':
      'Собирайте очистки фруктов и овощей в небольшой контейнер.',
  'Keep plastic and other packaging out of it.':
      'Не кладите туда пластик и другую упаковку.',
  'Check whether your local service accepts food waste.':
      'Проверьте, принимает ли местная служба пищевые отходы.',
  'Prepare a small batch of clean paper or cardboard for collection.':
      'Подготовьте к сбору небольшую партию чистой бумаги или картона.',
  'Collect five clean paper or cardboard items.':
      'Соберите пять чистых бумажных предметов или изделий из картона.',
  'Remove food and plastic wrapping.':
      'Уберите остатки еды и пластиковую упаковку.',
  'Keep the items dry and flatten boxes.':
      'Сохраните предметы сухими и сложите коробки.',
  'Confirm local collection rules before putting them out.':
      'Перед сдачей уточните местные правила приёма.',
  'Repair, donate or creatively reuse one item instead of throwing it away.':
      'Почините, отдайте или повторно используйте вещь вместо того, чтобы выбрасывать.',
  'Choose an item that is still safe to use.':
      'Выберите вещь, которой ещё безопасно пользоваться.',
  'Clean it, repair it, donate it or follow a Second Life idea.':
      'Очистите или почините её, отдайте кому-нибудь либо используйте идею из раздела «Вторая жизнь».',
  'Mark the project complete in the ideas section.':
      'Отметьте выполнение проекта в разделе идей.',
  'Come back for the next challenges.': 'Возвращайтесь за новыми заданиями.',
  'You’re all caught up for this period. Come back for the next challenges.':
      'На этот период заданий больше нет. Возвращайтесь за новыми.',
  'Points to next level': 'до следующего уровня',
  'Empty and rinse the container. Check whether this plastic type is accepted locally.':
      'Опорожните и промойте контейнер. Проверьте, принимают ли такой пластик в вашем районе.',
  'Keep paper clean and dry. Flatten cardboard before collection.':
      'Сохраняйте бумагу сухой и чистой. Перед сдачей сложите картон.',
  'Use a bottle and jar collection point. Keep ceramics and mirrors separate.':
      'Сдайте бутылки и банки в пункт приёма стекла. Керамику и зеркала сдавайте отдельно.',
  'Empty cans and check local rules for foil and small metal items.':
      'Опорожните банки и уточните правила приёма фольги и мелких металлических предметов.',
  'Use your local food waste or compost collection if available.':
      'Воспользуйтесь местным сбором пищевых отходов или компостированием, если они доступны.',
  'Donate clean wearable clothes or turn worn cotton into cleaning cloths.':
      'Отдайте чистую одежду в хорошем состоянии или сделайте из старого хлопка салфетки.',
  'Take electronics to a designated e-waste point. Do not put batteries in household bins.':
      'Сдайте электронику в специальный пункт. Не выбрасывайте батарейки в бытовой мусор.',
  'Check the local guide before disposing. Reuse the item if it is still safe and useful.':
      'Перед утилизацией проверьте местные правила. Если вещь безопасна и полезна, используйте её снова.',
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

/// Заменяет стандартный Text и показывает перевод для выбранного языка.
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
