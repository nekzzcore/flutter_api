# Приложение с API — Публикации

Учебное Flutter-приложение получает список публикаций с публичного REST API [JSONPlaceholder](https://jsonplaceholder.typicode.com/guide/) с помощью [Dio](https://pub.dev/packages/dio).

На главном экране отображаются заголовок, текст, идентификатор публикации и идентификатор автора. Данные загружаются автоматически при открытии приложения.

## Возможности

- GET-запрос к `https://jsonplaceholder.typicode.com/posts`.
- Ручной парсинг JSON в типизированные объекты `Post`.
- Обработка HTTP-ошибок, отсутствия соединения, тайм-аутов и некорректных данных.
- Индикатор загрузки, состояние пустого списка, кнопка повторного запроса.
- Обновление по кнопке или жестом pull-to-refresh.
- Адаптивный интерфейс Material 3, прокручиваемый список `ListView.separated`.

## Запуск

Установите [Flutter SDK](https://docs.flutter.dev/get-started/install) (стабильный канал, Dart 3.8+), Git и Google Chrome. Для получения данных требуется доступ к интернету. Ключ API не нужен.

В терминале, в корне проекта:

```bash
flutter doctor
flutter pub get
flutter run -d chrome
```

В репозитории есть готовая web-конфигурация.

### Запуск на Android

Для мобильного запуска установите Android Studio и настройте Android SDK. Сгенерируйте стандартные платформенные файлы Flutter (код в `lib/` сохранится):

```bash
flutter create --platforms=android --project-name=api_posts .
flutter pub get
```

В файле `android/app/src/main/AndroidManifest.xml` добавьте разрешение на интернет непосредственно внутри элемента `manifest`, перед `application`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Запустите эмулятор или подключите телефон, затем выполните:

```bash
flutter devices
flutter run
```

## Структура проекта

```text
lib/
  main.dart                  # Запуск приложения и тема
  models/post.dart           # Модель Post и метод fromJson
  services/posts_api.dart    # Dio, GET-запрос, парсинг и обработка ошибок
  screens/posts_screen.dart  # Главный экран и состояния интерфейса
test/
  post_test.dart             # Тесты модели
  posts_api_test.dart        # Тесты сетевого слоя без реального API
  posts_screen_test.dart     # Тесты загрузки и повторного запроса UI
web/                         # Конфигурация Flutter Web
```

## Как работает приложение

1. При открытии экрана вызывается асинхронный метод `fetchPosts()`.
2. Dio отправляет GET-запрос и декодирует JSON-ответ в список.
3. Метод `Post.fromJson()` проверяет типы полей и создаёт объекты Dart.
4. После получения ответа `setState()` обновляет интерфейс.
5. Если запрос завершился ошибкой, отображается понятное сообщение и кнопка повторной попытки. При уничтожении экрана активный запрос отменяется, а проверка `mounted` предотвращает обновление закрытого виджета.

## Проверка

```bash
flutter analyze
flutter test
flutter build web
```

В GitHub Actions добавлен workflow для автоматического анализа, тестов и сборки web-версии. Тесты используют ответы, имитирующие API, поэтому для их выполнения реальный сервер не нужен.

## Источники

- [Документация Dio](https://pub.dev/packages/dio)
- [JSONPlaceholder](https://jsonplaceholder.typicode.com/)
- [Документация Flutter](https://docs.flutter.dev/)
