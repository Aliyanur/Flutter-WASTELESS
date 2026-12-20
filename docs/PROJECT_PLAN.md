# WASTELESS — Project Planning

## 1. Описание

WASTELESS — мобильный помощник для сокращения бытовых отходов. Пользователь выбирает предмет или фотографирует его, подтверждает категорию и изучает варианты Reuse, Recycle и Dispose. Сохранённые действия формируют историю, баллы и статистику. Каталог идей, задания и карта пунктов приёма дополняют основной сценарий.

## 2. Problem Statement

Людям бывает сложно определить, можно ли повторно использовать предмет, как подготовить его к переработке и где его принимают. Правила зависят от региона. Приложение объединяет понятные рекомендации и помогает отслеживать собственные действия.

## 3. Цели

- Упростить выбор способа обращения с отходами.
- Предлагать практические идеи повторного использования.
- Показывать реальные пункты приёма при наличии данных.
- Поддерживать мотивацию через задания и Eco Points.
- Демонстрировать Flutter, Dart, управление состоянием, навигацию, хранение данных и интеграцию API.

## 4. Аудитория

| Группа | Потребность |
|---|---|
| Студенты | Доступные идеи и простые инструкции |
| Семьи | Организация домашней сортировки |
| Новички | Понятные рекомендации по материалам |
| Любители DIY | Материалы и шаги для повторного использования |

## 5. Пользовательские сценарии

1. Первый запуск → onboarding → вход, регистрация или явно обозначенный локальный режим → Home.
2. Scan → камера, галерея или ручной выбор → подтверждение категории → рекомендации → сохранение действия → обновление истории и статистики.
3. Explore → поиск идеи → детали → избранное или отметка выполнения → история.
4. Map → разрешение геолокации или выбор области → фильтр → карточка реального пункта → внешний маршрут.
5. Challenges → просмотр задания → отметка выполнения → однократная награда за период.
6. Impact → выбор недели или месяца → график действий → история.
7. Profile → редактирование профиля → настройки темы, языка и приватности → выход.

## 6. Экраны

| № | Экран | Назначение |
|---|---|---|
| 1 | Splash | Логотип и выбор начального маршрута |
| 2 | Onboarding | Три страницы знакомства |
| 3 | Authentication | Вход, регистрация, восстановление пароля |
| 4 | Home | Сканер, прогресс, задания, активность |
| 5 | Scanner | Камера, галерея, ручной выбор |
| 6 | Waste Result | Рекомендации Reuse, Recycle, Dispose |
| 7 | Second Life Ideas | Поиск, фильтры, избранное |
| 8 | Idea Details | Материалы, шаги, время, выполнение |
| 9 | Recycling Guide | Категории и подробные инструкции |
| 10 | Recycling Map | Пункты, фильтры, маршрут |
| 11 | Eco Impact | Статистика за неделю и месяц |
| 12 | Challenges | Задания, награды, достижения |
| 13 | History | Поиск, сортировка, детали и удаление |
| 14 | Profile | Профиль, достижения, редактирование |
| 15 | Settings | Тема, язык, уведомления, аккаунт, помощь |

Дополнительные страницы включают детали справочника и истории, редактирование профиля, Privacy, Help и About. Для каждой страницы предусмотрен отдельный Dart-файл.

## 7. Требования

### Функциональные

| ID | Требование |
|---|---|
| FR01 | Сохранять завершение onboarding |
| FR02 | Поддерживать явно обозначенный local demo sign-in/register/logout; защищённая Firebase-аутентификация остаётся будущей интеграцией |
| FR03 | Получать фото из камеры и галереи с обработкой отказа |
| FR04 | Позволять вручную выбрать категорию |
| FR05 | Показывать рекомендации и сохранять выбранное действие |
| FR06 | Искать и фильтровать идеи, хранить избранное |
| FR07 | Показывать справочник и его ограничения по регионам |
| FR08 | Загружать пункты приёма из географического источника |
| FR09 | Рассчитывать статистику из записей |
| FR10 | Начислять награду за задание один раз за период |
| FR11 | Редактировать профиль и настройки |
| FR12 | Просматривать, фильтровать и удалять свои записи |

### Нефункциональные

Android и iOS, адаптивные экраны, SafeArea, поддержка клавиатуры, контрастные светлая и тёмная темы, подписи для доступности, состояния загрузки, ошибки и пустые списки. UI отделён от данных. Основные записи сохраняются между запусками.

## 8. Архитектура

Текущая реализация использует feature-first структуру, GoRouter, Riverpod Notifier providers и SharedPreferences. Для карты UI вызывает HTTP-клиент к Nominatim/Overpass. Отдельные repository/domain слои и Firebase в текущем приложении не реализованы.

```mermaid
flowchart TD
  UI[Flutter UI] --> N[GoRouter navigation]
  UI --> P[Riverpod Notifier providers]
  P --> L[SharedPreferences local data]
  UI --> M[HTTP map requests]
  M --> O[OpenStreetMap Nominatim and Overpass]
  P -. future integration .-> F[Firebase]
```

Локальный режим хранит профиль на устройстве и явно обозначается как демонстрационный. Firebase требует настроенного проекта и проверки конфигурации Android/iOS; подключение не входит в текущую реализацию.

## 9. Предлагаемая структура

```text
wasteless/
  android/
  ios/
  assets/
    images/{onboarding,ideas,categories}/
    data/{reuse_ideas,recycling_guide,challenges}.json
  lib/
    main.dart
    app/{app.dart,router.dart,bootstrap.dart}
    core/
      constants/
      theme/{app_colors,app_typography,light_theme,dark_theme}.dart
      errors/
      services/
      widgets/
    features/
      splash/presentation/
      onboarding/{data,application,presentation}/
      auth/{data,domain,application,presentation}/
      home/presentation/
      scanner/{data,domain,application,presentation}/
      waste_result/presentation/
      reuse_ideas/{data,domain,application,presentation}/
      recycling_guide/{data,domain,presentation}/
      recycling_map/{data,domain,application,presentation}/
      eco_impact/{application,presentation}/
      challenges/{data,domain,application,presentation}/
      history/{data,domain,application,presentation}/
      profile/{data,application,presentation}/
      settings/{data,application,presentation}/
    shared/models/
  test/{unit,widget}/
  integration_test/
  docs/
  pubspec.yaml
  analysis_options.yaml
  README.md
  DEVELOPMENT_LOG.md
```

Структура целевая. Файлы приложения будут создаваться на следующих этапах. В presentation страницы размещаются в pages, общие для модуля виджеты в widgets.

## 10. Стек

| Средство | Назначение |
|---|---|
| Flutter, Dart | Общий мобильный интерфейс и типизированная логика |
| Riverpod | Состояние и зависимости |
| go_router | Маршруты и перенаправления |
| SharedPreferences | Тема, язык и onboarding |
| SQLite | Локальная история и записи |
| Firebase Auth, Firestore | Авторизация и облачные данные |
| image_picker | Камера и галерея |
| geolocator | Геолокация с разрешения |
| flutter_map, OpenStreetMap | Карта и географические данные |
| http | Запросы JSON |
| fl_chart | Графики |
| url_launcher | Внешние маршруты |
| flutter_test | Проверки виджетов и логики |

Версии выбираются при настройке с учётом SDK. Для поиска пунктов нужен отдельный источник данных, например Overpass API. Картографические тайлы сами по себе не содержат списка пунктов.

## 11. Навигация

```mermaid
flowchart TD
  Splash --> Onboarding
  Splash --> Auth
  Splash --> Home
  Onboarding --> Auth
  Auth --> Home
  Home --> Scan
  Scan --> Result
  Result --> Ideas
  Result --> Guide
  Home --> Explore
  Explore --> Ideas
  Ideas --> Details
  Explore --> Map
  Home --> Impact
  Impact --> Challenges
  Impact --> History
  Home --> Profile
  Profile --> Settings
```

Основная нижняя навигация содержит Home, Explore, Scan, Impact и Profile. Splash выбирает маршрут по состоянию onboarding и сессии.

## 12. Модель данных

| Сущность | Поля |
|---|---|
| User | id, username, email, avatarUrl?, createdAt |
| WasteActivity | id, userId, itemName, category, action, imagePath?, points, createdAt, ideaId? |
| ReuseIdea | id, title, category, description, imageAsset, materials[], steps[], difficulty, estimatedMinutes |
| Challenge | id, title, description, period, target, rewardPoints |
| ChallengeCompletion | userId, challengeId, periodKey, completedAt, awardedPoints |
| Favorite | userId, ideaId, createdAt |
| RecyclingGuide | category, accepted[], notAccepted[], preparation[], commonMistakes[], disposalNotes[] |

```mermaid
erDiagram
  USER ||--o{ WASTE_ACTIVITY : records
  USER ||--o{ FAVORITE : saves
  REUSE_IDEA ||--o{ FAVORITE : referenced_by
  USER ||--o{ CHALLENGE_COMPLETION : completes
  CHALLENGE ||--o{ CHALLENGE_COMPLETION : awards
  REUSE_IDEA ||--o{ WASTE_ACTIVITY : references
```

Предлагаемые игровые баллы: Reuse 15, Recycle 10, Dispose 5, ежедневное задание 20, еженедельное 50. Баллы не измеряют экологическую выгоду. Уникальная комбинация пользователя, задания и периода предотвращает повторную награду. Статистика рассчитывается по сохранённым действиям и завершениям. Удаление действия исключает его баллы из суммы.

## 13. Этапы

1. Project Planning — согласование архитектуры и требований.
2. UI/UX Design — дизайн-система, схемы экранов и состояния.
3. Project Setup — Flutter, темы, маршруты, общие компоненты.
4. Core Screens — Splash, onboarding, auth, Home.
5. Main Features — scanner, result, ideas, guide, map, impact, challenges, history, profile, settings.
6. Data — модели, репозитории, локальная база, Firebase и API.
7. State Management — Riverpod применяется с начала разработки, затем проверяется полнота покрытия.
8. Testing — тесты логики и интерфейса, исправления.
9. Documentation — README, схемы и журнал.
10. Release — конфигурация и фактическая сборка.
11. Presentation — сценарий демонстрации и ответы на вопросы.

## 14. Критерии оценивания

| Критерий | Вес | Планируемое доказательство |
|---|---:|---|
| Functionality | 10% | Полный сценарий выбора и сохранения |
| Dart Skills | 10% | Модели, коллекции, async и обработка ошибок |
| Flutter Widgets | 5% | Темы и общие виджеты |
| State Management & Architecture | 10% | Riverpod и репозитории |
| Navigation & UX | 5% | Маршруты и обратная связь |
| Data Integration | 5% | JSON, SQLite, Firebase и API |
| Testing & Accessibility | 5% | Тесты и доступные элементы |
| Code Quality | 10% | Модули и документация |
| Originality | 10% | Second Life и задания |
| Documentation & Release | 10% | README и результаты сборки |
| Presentation | 20% | Демонстрация и технические ответы |

## 15. Риски и ограничения

- Без модели распознавания категория выбирается вручную.
- Без Firebase доступен явно обозначенный локальный режим.
- При отказе в камере доступны галерея и ручной выбор.
- При отказе в геолокации доступен выбор области.
- Сетевые ошибки карты требуют повторного запроса и состояния ошибки. Демонстрационные точки маркируются Demo Data.
- Правила приёма уточняются у местного оператора.
- Повторные награды предотвращаются уникальным ключом периода.
- Сборка iOS требует macOS и Xcode. Результат сборки фиксируется после запуска команды.

## 16. Предварительная визуальная концепция

Eco-Futurism, Playful Sustainability, Premium Minimalism. Палитра: Forest Green #176B4D, Fresh Green #48C78E, Electric Lime #C7F36B, Warm Coral #FF8066, Soft Cream #F8F7F0, Dark Forest #102B23, White #FFFFFF. Предлагаемый шрифт Manrope. Детальная дизайн-система относится к этапу 2.
