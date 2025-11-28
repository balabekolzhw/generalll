# Онлайн Курсы - Flutter Приложение

Полнофункциональное приложение для создания и прохождения онлайн курсов с возможностью загрузки видео.

## Возможности

- Регистрация и аутентификация пользователей
- Создание собственных курсов
- Загрузка видео для уроков
- Просмотр курсов и видео уроков
- Запись на курсы
- Профиль пользователя
- Поиск и фильтрация курсов по категориям
- Предпросмотр уроков

## Технологии

- **Flutter** - фреймворк для кроссплатформенной разработки
- **Firebase Authentication** - аутентификация пользователей
- **Cloud Firestore** - база данных для хранения курсов и пользователей
- **Firebase Storage** - хранение видео файлов и изображений
- **Provider** - управление состоянием
- **Video Player & Chewie** - воспроизведение видео
- **Image Picker & File Picker** - загрузка медиа файлов

## Установка и настройка

### Предварительные требования

1. Flutter SDK (последняя стабильная версия)
2. Android Studio или Xcode
3. Аккаунт Firebase

### Шаг 1: Клонирование репозитория

```bash
git clone <repository-url>
cd online_courses_app
```

### Шаг 2: Установка зависимостей

```bash
flutter pub get
```

### Шаг 3: Настройка Firebase

1. Создайте новый проект в [Firebase Console](https://console.firebase.google.com/)

2. Для Android:
   - Добавьте Android приложение в Firebase проект
   - Package name: `com.example.online_courses_app`
   - Скачайте `google-services.json`
   - Поместите файл в `android/app/`

3. Для iOS (опционально):
   - Добавьте iOS приложение в Firebase проект
   - Bundle ID: `com.example.onlineCoursesApp`
   - Скачайте `GoogleService-Info.plist`
   - Поместите файл в `ios/Runner/`

4. Включите следующие сервисы в Firebase Console:
   - **Authentication**: Email/Password
   - **Cloud Firestore**: Создайте базу данных
   - **Storage**: Включите хранилище

### Шаг 4: Настройка Firestore Rules

В Firebase Console -> Firestore Database -> Rules, установите следующие правила:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Пользователи
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }

    // Курсы
    match /courses/{courseId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.instructorId;
    }
  }
}
```

### Шаг 5: Настройка Storage Rules

В Firebase Console -> Storage -> Rules, установите следующие правила:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /courses/{courseId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    match /users/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
  }
}
```

## Запуск приложения

### Для Android

```bash
flutter run
```

### Для iOS

```bash
cd ios
pod install
cd ..
flutter run
```

## Структура проекта

```
lib/
├── models/              # Модели данных
│   ├── user_model.dart
│   ├── course_model.dart
│   └── lesson_model.dart
├── services/            # Сервисы и провайдеры
│   ├── auth_service.dart
│   ├── auth_provider.dart
│   ├── course_service.dart
│   ├── course_provider.dart
│   └── storage_service.dart
├── screens/             # Экраны приложения
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   ├── home_screen.dart
│   │   ├── courses_tab.dart
│   │   ├── my_courses_tab.dart
│   │   └── profile_tab.dart
│   └── course/
│       ├── course_detail_screen.dart
│       ├── create_course_screen.dart
│       ├── add_lesson_screen.dart
│       └── video_player_screen.dart
├── widgets/             # Переиспользуемые виджеты
│   └── course_card.dart
└── main.dart            # Точка входа
```

## Основные функции

### Для преподавателей:
- Создание новых курсов
- Загрузка видео уроков
- Редактирование курсов
- Управление уроками
- Просмотр статистики студентов

### Для студентов:
- Просмотр доступных курсов
- Запись на курсы
- Просмотр видео уроков
- Отслеживание прогресса
- Поиск курсов по категориям

## Безопасность

- Все данные защищены Firebase Security Rules
- Видео доступны только зарегистрированным пользователям
- Уроки доступны только студентам, записанным на курс (кроме уроков с предпросмотром)
- Редактирование курсов доступно только их создателям

## Требования к устройству

- Android: API 21 (Android 5.0) или выше
- iOS: iOS 12.0 или выше
- Стабильное интернет соединение для загрузки и просмотра видео

## Известные ограничения

- Максимальный размер видео зависит от настроек Firebase Storage
- Требуется подключение к интернету для всех операций

## Разработка

Это приложение создано для дипломной работы с акцентом на:
- Чистую архитектуру кода
- Масштабируемость
- Удобный пользовательский интерфейс
- Надежность и безопасность

## Лицензия

Этот проект создан в образовательных целях.
