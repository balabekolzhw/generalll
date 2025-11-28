# Пошаговая настройка Firebase для приложения

## Шаг 1: Создание проекта Firebase

1. Перейдите на [Firebase Console](https://console.firebase.google.com/)
2. Нажмите "Добавить проект" (Add project)
3. Введите название проекта: "Online Courses App"
4. Отключите Google Analytics (опционально)
5. Нажмите "Создать проект"

## Шаг 2: Добавление Android приложения

1. В консоли Firebase выберите ваш проект
2. Нажмите на иконку Android
3. Введите package name: `com.example.online_courses_app`
4. App nickname (опционально): "Online Courses"
5. Нажмите "Зарегистрировать приложение"
6. Скачайте `google-services.json`
7. Поместите файл в `android/app/google-services.json`
8. Нажмите "Далее" и "Продолжить в консоль"

## Шаг 3: Настройка Authentication

1. В боковом меню выберите "Build" → "Authentication"
2. Нажмите "Get started"
3. Во вкладке "Sign-in method" выберите "Email/Password"
4. Включите "Email/Password"
5. Нажмите "Сохранить"

## Шаг 4: Настройка Cloud Firestore

1. В боковом меню выберите "Build" → "Firestore Database"
2. Нажмите "Create database"
3. Выберите режим запуска: "Start in test mode" (для разработки)
4. Выберите регион (например, europe-west)
5. Нажмите "Enable"

### Настройка правил безопасности Firestore:

После создания базы данных, перейдите во вкладку "Rules" и замените содержимое на:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Правила для пользователей
    match /users/{userId} {
      // Чтение доступно всем аутентифицированным пользователям
      allow read: if request.auth != null;
      // Запись только для владельца
      allow write: if request.auth != null && request.auth.uid == userId;
    }

    // Правила для курсов
    match /courses/{courseId} {
      // Чтение доступно всем аутентифицированным пользователям
      allow read: if request.auth != null;
      // Создание доступно всем аутентифицированным
      allow create: if request.auth != null;
      // Обновление и удаление только для создателя курса
      allow update, delete: if request.auth != null &&
                              request.auth.uid == resource.data.instructorId;
    }
  }
}
```

Нажмите "Publish"

## Шаг 5: Настройка Storage

1. В боковом меню выберите "Build" → "Storage"
2. Нажмите "Get started"
3. Выберите "Start in test mode"
4. Выберите регион (тот же, что и для Firestore)
5. Нажмите "Done"

### Настройка правил безопасности Storage:

Перейдите во вкладку "Rules" и замените содержимое на:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Правила для файлов курсов
    match /courses/{courseId}/{allPaths=**} {
      // Чтение доступно всем аутентифицированным
      allow read: if request.auth != null;
      // Запись доступна всем аутентифицированным (проверка на стороне приложения)
      allow write: if request.auth != null;
    }

    // Правила для файлов пользователей
    match /users/{userId}/{allPaths=**} {
      // Чтение доступно всем аутентифицированным
      allow read: if request.auth != null;
      // Запись только для владельца
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

Нажмите "Publish"

## Шаг 6: Создание индексов для Firestore (опционально)

Для оптимизации запросов можно создать составные индексы:

1. Перейдите в "Firestore Database" → "Indexes"
2. Нажмите "Create Index"
3. Создайте индекс для коллекции `courses`:
   - Collection ID: `courses`
   - Fields to index:
     - `category` - Ascending
     - `createdAt` - Descending
   - Query scope: Collection
4. Нажмите "Create"

## Шаг 7: Запуск приложения

1. Убедитесь, что `google-services.json` находится в `android/app/`
2. Откройте терминал в корне проекта
3. Выполните команду:

```bash
flutter pub get
flutter run
```

## Тестирование функций

### 1. Регистрация пользователя
- Откройте приложение
- Нажмите "Зарегистрироваться"
- Введите email, пароль и имя
- Проверьте, что пользователь появился в Firebase Console → Authentication

### 2. Создание курса
- Войдите в приложение
- Перейдите во вкладку "Мои курсы"
- Нажмите "Создать курс"
- Заполните данные курса
- Проверьте, что курс появился в Firestore Database

### 3. Загрузка видео
- Откройте созданный курс
- Нажмите "Добавить урок"
- Выберите видео файл
- Дождитесь загрузки
- Проверьте, что видео появилось в Storage

## Мониторинг использования

### Квоты бесплатного плана Firebase:

**Authentication:**
- 10,000 телефонных аутентификаций/месяц

**Firestore:**
- 1 ГБ хранилища
- 10 ГБ исходящего трафика/месяц
- 50,000 операций чтения/день
- 20,000 операций записи/день

**Storage:**
- 5 ГБ хранилища
- 1 ГБ исходящего трафика/день
- 20,000 операций загрузки/день
- 50,000 операций скачивания/день

Следите за использованием в разделе "Usage and billing" в Firebase Console.

## Переход на Production

Когда приложение будет готово к production:

1. **Обновите правила Firestore и Storage** на более строгие
2. **Включите App Check** для защиты от ботов
3. **Настройте резервное копирование** Firestore
4. **Перейдите на платный план** если нужно больше ресурсов
5. **Настройте мониторинг** производительности

## Решение проблем

### Ошибка: "google-services.json not found"
- Убедитесь, что файл находится в `android/app/google-services.json`
- Выполните `flutter clean` и `flutter pub get`

### Ошибка: "FirebaseException: PERMISSION_DENIED"
- Проверьте правила безопасности в Firestore/Storage
- Убедитесь, что пользователь аутентифицирован

### Видео не загружается
- Проверьте размер файла (макс. зависит от настроек Storage)
- Проверьте интернет соединение
- Проверьте правила Storage

## Дополнительные ресурсы

- [Документация Firebase](https://firebase.google.com/docs)
- [Flutter Fire](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
